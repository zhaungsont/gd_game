#include "StreetEncounter.h"
#include "TaipeiCharacter.h"
#include "Taipei.h"
#include "Animation/AnimSequence.h"
#include "Camera/CameraComponent.h"
#include "Components/CapsuleComponent.h"
#include "Components/DecalComponent.h"
#include "Components/PointLightComponent.h"
#include "Components/SkeletalMeshComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/SkeletalMesh.h"
#include "Engine/StaticMeshActor.h"
#include "EngineUtils.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "Kismet/GameplayStatics.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "Sound/SoundWave.h"

#include "Engine/World.h"

void AStreetEncounter::Mark(FString Id,const FHitResult& Hit,float Size)
{
    if (!Hit.bBlockingHit || !FX.FindRef(Id)) return;
    FRotator R=(-Hit.ImpactNormal).Rotation();
    R.Roll=FMath::FRandRange(-180.f,180.f);
    if (auto* D=UGameplayStatics::SpawnDecalAtLocation(this,FX[Id],FVector(5,Size,Size),Hit.ImpactPoint,R,0))
    {
        D->SetSortOrder(7);D->SetFadeScreenSize(.0004f);
        Marks.Add(D);
        if (Marks.Num()>84)
        {
            if (IsValid(Marks[0])) Marks[0]->DestroyComponent();
            Marks.RemoveAt(0);
        }
    }
}

void AStreetEncounter::Splash(FString Id,FVector P,FVector V,float Size,float Life,bool bRock)
{
    if (Effects.Num()>=90) return;
    auto* Comp=NewObject<UStaticMeshComponent>(this);
    Comp->SetStaticMesh(bRock?Stone.Get():Plane.Get());
    Comp->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    Comp->SetCanEverAffectNavigation(false);
    Comp->SetCastShadow(bRock);
    if (!bRock) Comp->SetMaterial(0,FX[Id]);
    Comp->SetWorldLocation(P);Comp->SetWorldScale3D(FVector(Size*.01f));
    Comp->RegisterComponent();
    FStreetEffect& Item=Effects.Emplace_GetRef();
    Item.Mesh=Comp;Item.Left=Item.Span=Life;Item.Velocity=V;
    Item.Width=Size;Item.Spin=FMath::FRandRange(0.f,360.f);Item.bRock=bRock;
}

void AStreetEncounter::Throw(AStreetWalker* W)
{
    AActor* Prop=W->Debris.Get();
    if (!IsValid(Prop) || Spent.Contains(Prop)) return;
    Prop->SetActorHiddenInGame(true);Prop->SetActorEnableCollision(false);
    Spent.Add(Prop);
    FVector P=W->GetActorLocation()+FVector(0,0,55);
    FVector Delta=Hero->GetActorLocation()-P;
    float T=FMath::Clamp(float(Delta.Size()/850),.59f,1.34f);
    int32 Prev=Effects.Num();
    Splash(TEXT("Chip"),P,Delta/T+FVector(0,0,490*T),83,T+.4f,true);
    if (Effects.Num()>Prev)
        if (auto* A=Cast<AStaticMeshActor>(Prop)) Effects.Last().Mesh->SetStaticMesh(A->GetStaticMeshComponent()->GetStaticMesh());
    Sound(TEXT("alert"),.55f,.88f,W);
}

void AStreetEncounter::Burst(AActor* A)
{
    if (!IsValid(A) || Spent.Contains(A)) return;
    Spent.Add(A);A->SetActorHiddenInGame(true);A->SetActorEnableCollision(false);
    const FVector P=A->GetActorLocation()+FVector(0,0,58);
    Noise(P,4500);
    Sound(TEXT("echo"),.84f,.63f);
    Sound(TEXT("shot"),.64f,.51f);
    for (int32 i=0;i<9;++i) Splash(TEXT("Flash"),P,280*FMath::VRand()+FVector(0,0,150),176,.38f);
    for (AStreetWalker* W:Crowd)
    {
        if (!IsValid(W) || W->Life<=0) continue;
        const FVector D=W->GetActorLocation()-P;
        if (D.Size()>510 || GetWorld()->LineTraceTestByObjectType(P,P+D,FCollisionObjectQueryParams(ECC_WorldStatic))) continue;
        W->Burning=10;
        DamageWalker(W,D.Size()<325?155:31,D);
    }
    if (FVector::Dist(P,Hero->GetActorLocation())<385 &&
        !GetWorld()->LineTraceTestByObjectType(P,Hero->GetActorLocation(),FCollisionObjectQueryParams(ECC_WorldStatic))) HurtPlayer(45);
}

void AStreetEncounter::Shot()
{
    if (Delay>0 || ReloadAt>=0 || Draw>0 || Hero->Health<=0) return;
    bActive=true;
    if (Rounds[Slot]<=0)
    {
        if (Stock[Slot]) Reload(); else {Sound(TEXT("click"),.3f);Delay=.36f;}
        return;
    }
    --Rounds[Slot];++Shots;
    Delay=Slot?.218f:.145f;Recoil=0;Kick=1.f;FlashLeft=.069f;
    const float Gain=Quiet?.16f:1.f;
    Sound(TEXT("shot"),Gain*(Slot?.29f:.53f),Slot?1.12f:.91f);
    Sound(TEXT("TT33_Fire"),Gain*(Slot?.49f:.30f),Slot?1.f:.85f);
    Sound(TEXT("echo"),Gain*.18f,.95f);
    Flash->SetRelativeRotation(FRotator(90,FMath::FRandRange(0.f,360.f),0));
    const auto* Cam=Hero->GetFirstPersonCameraComponent();
    FVector Start=Cam->GetComponentLocation();
    const FVector Dir=Cam->GetForwardVector();
    if (!Quiet) Noise(Start,3100);
    FCollisionQueryParams Params(SCENE_QUERY_STAT(StreetFire),true,Hero);
    Params.AddIgnoredActor(this);
    FHitResult Hit;
    if (!GetWorld()->LineTraceSingleByChannel(Hit,Start,Start+Dir*17500,ECC_Visibility,Params)) return;
    const FVector P=Hit.ImpactPoint;
    if (AStreetWalker* W=Cast<AStreetWalker>(Hit.GetActor()))
    {
        const bool Head=Hit.BoneName=="Head" || P.Z-W->GetActorLocation().Z>60;
        Confirm=.18f;++Hits;
        for(int32 i=0;i<5;++i)
        {
            FString Id=FString::Printf(TEXT("Spray%d"),(Shots+i)%3);
            const FVector Spread=FMath::VRand()*FMath::FRandRange(93.f,228.f);
            Splash(Id,P-Dir*22,-Dir*70+Spread+FVector(0,0,77),i?43:84,.32f+i*.04f);
        }
        Splash(TEXT("Mist"),P-Dir*9,FMath::VRand()*49,38,.14f);
        FHitResult Back;
        for (FVector Travel : {Dir*390,Dir*94-FVector(0,0,236)})
            if (GetWorld()->LineTraceSingleByObjectType(Back,P,P+Travel,FCollisionObjectQueryParams(ECC_WorldStatic))) Mark(TEXT("Blood"),Back,FMath::FRandRange(28.f,51.f));
        DamageWalker(W,Head?112.f:(Slot?36.f:43.f),Dir,Hit.BoneName);
    }
    else
    {
        Sound(TEXT("impact"),.31f);
        Mark(TEXT("Chip"),Hit,5.6f);
        Splash(TEXT("Mist"),P+Hit.ImpactNormal*4,Hit.ImpactNormal*64,7,.12f);
        if (auto* A=Cast<AStaticMeshActor>(Hit.GetActor()))
        {
            const auto Name=A->GetStaticMeshComponent()->GetStaticMesh()->GetFName();
            if (Name=="gas_bottle_red" || Name=="jerry_can" || Name=="oil_barrel")
            {
                if (!Lit.Contains(A)) Lit.Add(A,3.f);
            }
        }
    }
}

void AStreetEncounter::Reload()
{
    if (ReloadAt>=0 || Draw>0 || Stock[Slot]<=0 || Rounds[Slot]==Capacity[Slot]) return;
    ReloadAt=0;Sound(TEXT("shift"),.23f);Aimed=false;
}

void AStreetEncounter::Switch()
{
    if (ReloadAt>=0 || Draw>0) return;
    Slot=1-Slot;Draw=.58f;FlashLeft=Delay=Zoom=Kick=0;Recoil=1;Sound(TEXT("shift"),.34f);
}

void AStreetEncounter::Animate(float Dt)
{
    const float Pace=FMath::Clamp(static_cast<float>(Hero->GetVelocity().Size2D()/600),0.f,1.f);
    Steps+=Dt*(Pace*12);
    Delay-=Dt;Draw-=Dt; Recoil+=Dt;FlashLeft-=Dt;Confirm-=Dt;DamageFade-=Dt;
    Kick*=FMath::Exp(-Dt*14);
    Zoom=FMath::FInterpTo(Zoom,Aimed && ReloadAt<0 && Draw<=0?1.f:0.f,Dt,13.f);
    auto* Camera=Hero->GetFirstPersonCameraComponent();
    Camera->SetFieldOfView(EntryFov-19*Zoom+Kick*1.3f);
    Camera->FirstPersonFieldOfView=87-12*Zoom;
    float Frame=0;
    if (Draw>0) Frame=164+30*(1-Draw/.58f);
    else if (ReloadAt>=0)
    {
        const float Prev=ReloadAt;
        ReloadAt+=Dt;
        const float Duration=Slot?3.21f:2.37f;
        const float Cue[4]={Slot?.62f:.25f,Slot?1.47f:1.31f,Slot?2.04f:1.68f,Slot?2.24f:1.83f};
        const TCHAR* Names[4]={TEXT("TT33_Mag_Out"),TEXT("TT33_Mag_In"),TEXT("TT33_Slide_Back"),TEXT("TT33_Slide_Forward")};
        for (int i=0;i<4;++i) if (Prev<Cue[i] && ReloadAt>=Cue[i])
        {
            Sound(Names[i],.46f,Slot?1:.9f);Sound(i==1?TEXT("catch"):TEXT("click"),.18f);
        }
        Frame=23+140*ReloadAt/Duration;
        if (ReloadAt>=Duration)
        {
            const int Add=FMath::Min(Stock[Slot],Capacity[Slot]-Rounds[Slot]);
            Stock[Slot]-=Add;Rounds[Slot]+=Add;ReloadAt=-1;Frame=0;
        }
    }
    else if (Recoil<.21f) Frame=1+21*Recoil/.21f;
    Hands[Slot]->SetVisibility(true);Hands[1-Slot]->SetVisibility(false);
    Hands[Slot]->SetPosition(Frame/30,false);
    float Sway=Pace*(1-Zoom)*.9f;
    const float Y=Slot?-13.6f*Zoom:-7.83f*Zoom;
    const float Z=Slot?4.1f*Zoom:1.56f*Zoom;
    const FVector Offset(-1.72*Kick,Y+Sway*FMath::Sin(Steps),Z+Sway*FMath::Cos(Steps*2)-.34f);
    Hands[Slot]->SetRelativeLocationAndRotation(Offset,FRotator(.63*Kick,0,.31*Pace*FMath::Sin(Steps)));
    const FVector End=FVector(Slot?62:75,Slot?13:7.8,Slot?-6.4:-8.6)+Offset;
    Flash->SetRelativeLocation(End);
    Light->SetRelativeLocation(End*.65);
    Flash->SetVisibility(FlashLeft>0);
    const float Fade=FMath::Max(0.f,FlashLeft/.069f);
    Flash->SetRelativeScale3D(FVector((Slot?.22f:.29f)*FMath::Sqrt(Fade)*(Quiet?.43f:1)));
    Light->SetIntensity(Fade*(Quiet?34:580));
    for (int i=Effects.Num()-1;i>=0;--i)
    {
        auto& E=Effects[i];
        FVector P=E.Mesh->GetComponentLocation();
        FVector New=P+E.Velocity*Dt;
        E.Left-=Dt;
        if (E.bRock)
        {
            E.Velocity.Z-=980*Dt;
            FHitResult Hit;
            FCollisionQueryParams Params;
            if (GetWorld()->SweepSingleByObjectType(Hit,P,New,FQuat::Identity,FCollisionObjectQueryParams(ECC_WorldStatic),FCollisionShape::MakeSphere(11),Params)) E.Left=0;
            else if (FVector::Dist(New,Hero->GetActorLocation())<81) {HurtPlayer(8);E.Left=0;}
            E.Mesh->AddLocalRotation(FRotator(330*Dt,490*Dt,0));
        }
        else
        {
            E.Velocity.Z-=Dt*492;
            float T=1-E.Left/E.Span;
            E.Mesh->SetWorldScale3D(FVector(E.Width*.01f*(.61f+.94f*T)*FMath::Clamp((1-T)*2.3f,0.f,1.f)));
            E.Mesh->SetWorldRotation(FRotationMatrix::MakeFromZ(Camera->GetComponentLocation()-P).ToQuat()*FQuat(FVector::UpVector,FMath::DegreesToRadians(E.Spin)));
        }
        E.Mesh->SetWorldLocation(New);
        if (E.Left<=0) {E.Mesh->DestroyComponent();Effects.RemoveAtSwap(i);}
    }
}
