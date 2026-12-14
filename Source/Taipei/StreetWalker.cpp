#include "StreetEncounter.h"
#include "TaipeiCharacter.h"
#include "Taipei.h"
#include "Components/CapsuleComponent.h"
#include "Components/SkeletalMeshComponent.h"
#include "Components/StaticMeshComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "NavigationSystem.h"
#include "NavigationPath.h"
#include "Engine/DamageEvents.h"

AStreetWalker::AStreetWalker()
{
    GetCapsuleComponent()->InitCapsuleSize(32,89);
    GetCapsuleComponent()->SetCollisionResponseToChannel(ECC_Visibility,ECR_Ignore);
    auto* Move=GetCharacterMovement();
    Move->bRunPhysicsWithNoController=true;
    Move->MaxStepHeight=32;
    Move->SetWalkableFloorAngle(44);
    Move->MaxAcceleration=630;
    Move->BrakingDecelerationWalking=710;
    Move->bCanWalkOffLedges=false;
    Move->bOrientRotationToMovement=true;
    Move->RotationRate=FRotator(0,198,0);
    GetMesh()->SetRelativeLocationAndRotation(FVector(0,0,-88),FRotator(0,-90,0));
    GetMesh()->SetCanEverAffectNavigation(false);
    GetMesh()->SetCollisionEnabled(ECollisionEnabled::QueryOnly);
    GetMesh()->SetCollisionResponseToAllChannels(ECR_Ignore);
    GetMesh()->SetCollisionResponseToChannel(ECC_Visibility,ECR_Block);
    GetMesh()->VisibilityBasedAnimTickOption=EVisibilityBasedAnimTickOption::AlwaysTickPoseAndRefreshBones;
}

bool AStreetEncounter::ValidTarget(AActor* A) const
{
    if (!IsValid(A) || A->IsHidden() || A->ActorHasTag(TEXT("Dead")) || A->ActorHasTag(TEXT("Sanctuary"))) return false;
    if (A==Hero) return Hero->Health>0;
    return !(Quiet && Hero->bIsCrouched && A->ActorHasTag(TEXT("Follower")) && A->ActorHasTag(TEXT("Silenced")));
}

bool AStreetEncounter::Visible(AStreetWalker* W,AActor* A) const
{
    if (!ValidTarget(A)) return false;
    const FVector Delta=A->GetActorLocation()-W->GetActorLocation();
    const double D=Delta.Size();
    if (D>(A==Hero && Hero->bIsCrouched ? 1300 : 2500)) return false;
    if (D>230 && FVector::DotProduct(W->GetActorForwardVector(),Delta.GetSafeNormal2D())<.26) return false;
    FCollisionQueryParams Params(SCENE_QUERY_STAT(WalkerSight),false,W);
    Params.AddIgnoredActor(A);
    const FVector Eye=W->GetActorLocation()+FVector(0,0,55);
    return !GetWorld()->LineTraceTestByObjectType(Eye,A->GetActorLocation()+FVector(0,0,24),
        FCollisionObjectQueryParams(ECC_WorldStatic),Params);
}

void AStreetEncounter::Noise(FVector P,float Radius,bool Step)
{
    for (AStreetWalker* W : Crowd)
    {
        if (!IsValid(W) || W->Life<=0 || FVector::DistSquared(P,W->GetActorLocation())>Radius*Radius) continue;
        if (Visible(W,W->Target.Get()) || (!Step && W->StepMemory>0)) continue;
        W->Target.Reset();
        W->Last=P; W->Memory=10;
        W->State=Step ? TEXT("FOOTSTEPS") : TEXT("NOISE");
        W->StepMemory=Step ? .58f : 0;
        W->Scan=0;
    }
}

void AStreetWalker::MoveToward(const FVector& P,float Speed,float Dt)
{
    const FVector Here=GetActorLocation();
    if (FVector::Dist2D(Here,P)<48) return;
    GetCharacterMovement()->MaxWalkSpeed=Speed;
    Repath-=Dt;
    if (Repath<=0 || FVector::Dist2D(P,PathEnd)>310)
    {
        Repath=.55f+.033f*(Index%7);PathEnd=P;
        Path.Reset();Point=0;
        if (auto* Nav=FNavigationSystem::GetCurrent<UNavigationSystemV1>(GetWorld()))
        {
            FNavLocation Goal;
            if (Nav->ProjectPointToNavigation(P,Goal,FVector(140,140,220)))
            {
                auto* Route=UNavigationSystemV1::FindPathToLocationSynchronously(GetWorld(),GetNavAgentLocation(),Goal.Location,this);
                if (Route && Route->IsValid()) { Path=Route->PathPoints; Point=1; }
            }
        }
    }
    while (Path.IsValidIndex(Point) && FVector::Dist2D(Here,Path[Point])<36) ++Point;
    if (Path.Num() && !Path.IsValidIndex(Point)) return;
    const FVector Waypoint=Path.IsValidIndex(Point)?Path[Point]:P;
    AddMovementInput((Waypoint-Here).GetSafeNormal2D(),1,true);
}

void AStreetWalker::Freeze()
{
    if (Sleeping) return;
    Sleeping=true;
    GetMesh()->PutAllRigidBodiesToSleep();
    GetMesh()->SetComponentTickEnabled(false);
}

void AStreetWalker::Advance(AStreetEncounter& S,float Dt)
{
    if (Life<=0)
    {
        Age+=Dt;
        if (!Sleeping)
        {
            const double Speed=GetMesh()->GetPhysicsLinearVelocity(TEXT("Chest")).Size();
            Still=Speed<9 ? Still+Dt : 0;
            if ((Age>.8f && Still>.52f) || Age>4) Freeze();
        }
        if (Age>28) Destroy();
        return;
    }
    Memory-=Dt;Scan-=Dt; StepMemory-=Dt; Hurt-=Dt;Attack-=Dt;TossDelay-=Dt;
    if (Burning>0)
    {
        Burning-=Dt;BurnPulse-=Dt;
        if (BurnPulse<=0)
        {
            BurnPulse=.4f;
            S.Splash(TEXT("Flash"),GetActorLocation()+FVector(0,0,28),FVector(0,0,102),52,.42f);
            for (AStreetWalker* Other:S.Crowd)
                if (Other!=this && IsValid(Other) && Other->Life>0 && Other->Burning<=0 &&
                    FVector::DistSquared(Other->GetActorLocation(),GetActorLocation())<125*125) Other->Burning=10;
            S.DamageWalker(this,7,FVector::UpVector);
            if (Life<=0) return;
        }
    }
    if (Scan<=0)
    {
        Scan=.15f+.011f*(Index%5);
        AActor* Seen=Target.Get();
        if (!S.Visible(this,Seen))
        {
            Seen=nullptr;
            for (AActor* A:S.Targets) if (S.Visible(this,A)) {Seen=A;break;}
        }
        if (Seen)
        {
            if (!Target.IsValid() && S.Alert<=0) {S.Sound(TEXT("alert"),.65f,1,this);S.Alert=.5f;}
            Last=Seen->GetActorLocation();Memory=10;State=TEXT("CHASE");
        }
        else if (Target.IsValid()) State=TEXT("LAST SEEN");
        Target=Seen;
    }
    const FVector Here=GetActorLocation();
    const float Distance=FVector::Dist2D(Here,Last);
    if (Target.IsValid() && Attack<=0 && Swing<=0 && Hurt<=0)
    {
        if (Distance<133 && FMath::Abs(Here.Z-Last.Z)<110)
        {
            Swing=.9f;Attack=1.65f;HitDone=false;Throwing=false;
        }
        else if (Target.Get()==S.Hero && Distance>330 && Distance<1180 && TossDelay<=0)
        {
            TossDelay=4;
            for (AActor* Obj:S.Objects)
            {
                if (!IsValid(Obj) || S.Spent.Contains(Obj) || Obj->IsHidden()) continue;
                if (FVector::Dist(Obj->GetActorLocation(),Here)<184)
                {
                    Debris=Obj;Throwing=true;Swing=1.2f;Attack=2;TossDelay=12;HitDone=false;break;
                }
            }
        }
    }
    float Frame=FMath::Fmod(S.Clock*17+Index*5,30.f);
    if (Swing>0)
    {
        Swing-=Dt;
        SetActorRotation((Last-Here).GetSafeNormal2D().Rotation());
        Frame=Throwing ? 114+(1.2f-Swing)*30 : 69+(.9f-Swing)*30;
        if (!HitDone && Swing<.44f)
        {
            HitDone=true;
            if (Throwing) S.Throw(this);
            else if (Target.IsValid() && S.Visible(this,Target.Get()) &&
                FVector::Dist(Here,Target->GetActorLocation())<155)
            {
                if (Target.Get()==S.Hero) S.HurtPlayer(12);
                else Target->TakeDamage(12,FDamageEvent(),nullptr,this);
            }
        }
    }
    else if (Hurt>.06f) Frame=98+(.29f-Hurt)*50;
    else
    {
        if (Memory>0) MoveToward(Last,State==TEXT("NOISE")?105:140,Dt);
        else
        {
            State=TEXT("IDLE");
            if ((Rest-=Dt)<0)
            {
                Rest=4.5f+Index%5;
                Last=Home+FVector(FMath::FRandRange(-210.f,210.f),FMath::FRandRange(-174.f,174.f),0);
            }
            if (Rest<3) MoveToward(Last,70,Dt);
        }
        const float Speed=GetVelocity().Size2D();
        Phase=FMath::Fmod(Phase+Dt*Speed/163.f,1.f);
        if (Speed>12) Frame=31+Phase*36;
    }
    GetMesh()->SetPosition(FMath::Clamp(Frame,0.f,150.f)/30.f,false);
}
