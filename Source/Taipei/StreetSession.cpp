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

#include "Engine/Canvas.h"
#include "NavigationSystem.h"
#include "Engine/Engine.h"
#include "UnrealClient.h"

void AStreetEncounter::Tick(float Dt)
{
    if (!IsValid(Hero) || Hands.Num()!=2) { Destroy(); return; }
    auto* PC=Cast<APlayerController>(Hero->GetController());
    if (!PC || !PC->IsLocalController()) return;
    auto* HUD=Cast<AStreetHUD>(PC->GetHUD());
    if (!HUD) PC->ClientSetHUD(AStreetHUD::StaticClass());
    else HUD->Encounter=this;
    Alert-=Dt;NoticeFor-=Dt;Clock+=Dt;
    // A cooked street can load without cached tiles. Start one build after possession.
    if (!bNavigationChecked)
    {
        if (auto* Nav=FNavigationSystem::GetCurrent<UNavigationSystemV1>(GetWorld()))
        {
            bNavigationChecked=true;
            FNavLocation Sample;
            if (!Nav->ProjectPointToNavigation(Hero->GetActorLocation(),Sample,FVector(120,120,210)))
                Nav->Build();
        }
    }
    if (bTest) Test(Dt);
    if (PC->WasInputKeyJustPressed(EKeys::F4)) bDebug=!bDebug;
    if (PC->WasInputKeyJustPressed(EKeys::F5)) ResetScene(Population);
    if (PC->WasInputKeyJustPressed(EKeys::F6)) ResetScene(Population==18?1:Population==1?6:Population==6?0:18);
    if (Hero->Health<=0)
    {
        if ((Death+=Dt)>1.35f) ResetScene(Population);
        return;
    }
    if (PC->WasInputKeyJustPressed(EKeys::F))
    {
        Quiet=!Quiet;Sound(TEXT("click"),.28f);
        Hint(Quiet?TEXT("SUPPRESSED   /   Shots are silent to infected"):TEXT("LOUD   /   Nearby infected will investigate"));
    }
    if (PC->WasInputKeyJustPressed(EKeys::Q) || PC->WasInputKeyJustPressed(EKeys::MouseScrollUp) ||
        PC->WasInputKeyJustPressed(EKeys::MouseScrollDown)) Switch();
    if (PC->WasInputKeyJustPressed(EKeys::R)) Reload();
    Aimed=PC->IsInputKeyDown(EKeys::RightMouseButton);
    if (PC->WasInputKeyJustPressed(EKeys::LeftMouseButton) || (!Slot && PC->IsInputKeyDown(EKeys::LeftMouseButton))) Shot();
    const float Speed=Hero->GetVelocity().Size2D();
    if (Speed>44 || PC->WasInputKeyJustPressed(EKeys::SpaceBar)) bActive=true;
    if (Speed>44 && !Hero->bIsCrouched && Hero->GetCharacterMovement()->IsMovingOnGround())
        Noise(Hero->GetActorLocation(),Speed>650?1180:Speed>300?740:440,true);
    if (PC->WasInputKeyJustPressed(EKeys::B))
    {
        bActive=true;
        Noise(Hero->GetActorLocation()+Hero->GetActorForwardVector()*790,2350);
        Sound(TEXT("echo"),.24f);Hint(TEXT("NOISE TEST   /   Sight takes priority"));
    }
    Animate(Dt);
    for (auto It=Lit.CreateIterator();It;++It)
    {
        float& Time=It.Value();
        if (FMath::FloorToInt(Time*12)!=FMath::FloorToInt((Time-Dt)*12))
            Splash(TEXT("Flash"),It.Key()->GetActorLocation()+FVector(0,0,62),FVector(0,0,94),41,.4f);
        Time-=Dt;
        if (Time<=0) {Burst(It.Key());It.RemoveCurrent();}
    }
    for (AStreetWalker* W:Crowd) if (IsValid(W) && (bActive || W->Life<=0)) W->Advance(*this,Dt);
    for (int i=Loot.Num()-1;i>=0;--i)
    {
        UStaticMeshComponent* L=Loot[i];
        if (FVector::Dist(L->GetComponentLocation(),Hero->GetActorLocation())>154) continue;
        if (L->ComponentHasTag("Medic") || L->ComponentHasTag("Vendor") || L->ComponentHasTag("Courier"))
        {
            const float Gain=L->ComponentHasTag("Medic")?50:16;
            if (Hero->Health>=100) continue;
            Hero->Health=FMath::Min(100.f,Hero->Health+Gain);
            Hint(Gain>20?TEXT("MEDKIT"):TEXT("FOOD"));
        }
        else if (L->ComponentHasTag("Worker"))
        {
            Hint(FString::Printf(TEXT("+1   MATERIALS    /    %d"),++Materials));
        }
        else
        {
            const int Add=L->ComponentHasTag("Police")?24:8;
            Stock[Slot]+=Add;
            Hint(FString::Printf(TEXT("+%d   RESERVE"),Add));
        }
        Sound(TEXT("catch"),.28f);L->DestroyComponent();Loot.RemoveAtSwap(i);
    }
}

void AStreetHUD::DrawHUD()
{
    Super::DrawHUD();
    AStreetEncounter* E=Encounter;
    if (!IsValid(E) || !IsValid(E->Hero) || !Canvas) return;
    const float W=Canvas->SizeX,H=Canvas->SizeY,S=FMath::Max(.55f,H/1080);
    const FLinearColor Ink(.009f,.016f,.016f,.78f),White(.91f,.96f,.89f,1), Gold(.93f,.59f,.17f,1);
    const FLinearColor Red(.91f,.12f,.055f,1), Mint(.17f,.83f,.64f,1);
    auto Print=[&](FString Text,float X,float Y,float Size,FLinearColor Col)
    {
        DrawText(Text,FLinearColor::Black,X+1,Y+1,GEngine->GetMediumFont(),Size*S);
        DrawText(Text,Col,X,Y,GEngine->GetMediumFont(),Size*S);
    };
    float X=W*.5f,Y=H*.5f;
    if (E->DamageFade>0)
    {
        DrawRect(FLinearColor(.45f,.006f,.004f,E->DamageFade*.7f),0,0,W,H);
    }
    if (E->Hero->Health<=0)
    {
        DrawRect(Ink,0,0,W,H);
        Print(TEXT("DOWN    /    Restarting encounter"),X-178*S,Y,1.6f,Red);
        return;
    }
    const float Gap=(E->Aimed?3.f:5.f)+E->Kick*10;
    for (int i:{-1,1})
    {
        DrawLine(X+i*Gap*S,Y,X+i*(Gap+6)*S,Y,White,1.6f*S);
        DrawLine(X,Y+i*Gap*S,X,Y+i*(Gap+6)*S,White,1.6f*S);
        if(E->Confirm>0) for(int j:{-1,1}) DrawLine(X+7*i*S,Y+7*j*S,X+14*i*S,Y+14*j*S,Red,2.3f*S);
    }
    DrawRect(Ink,32*S,H-104*S,273*S,71*S);
    Print(FString::Printf(TEXT("HP   %03d"),int(E->Hero->Health)),48*S,H-96*S,1.5f,White);
    Print(FString::Printf(TEXT("STA   %03d"),int(E->Hero->Stamina)),171*S,H-93*S,1.23f,Mint);
    DrawRect(Red,48*S,H-57*S,1.02f*E->Hero->Health*S,5*S);
    DrawRect(Mint,171*S,H-57*S,1.16f*E->Hero->Stamina*S,5*S);
    DrawRect(Ink,W-334*S,H-104*S,302*S,71*S);
    Print(E->Slot?TEXT("SIDEARM"):TEXT("LONGARM"),W-316*S,H-94*S,1.21f,Gold);
    Print(E->ReloadAt>=0?TEXT("RELOADING"):E->Quiet?TEXT("SUPPRESSED"):TEXT("STANDARD"),W-316*S,H-66*S,1.04f,White);
    Print(FString::Printf(TEXT("%02d / %02d"),E->Rounds[E->Slot],E->Stock[E->Slot]),W-184*S,H-93*S,2.03f,White);
    DrawRect(Ink,W-251*S,32*S,219*S,47*S);
    Print(FString::Printf(TEXT("INFECTED    %02d / %02d"),E->Living(),E->Population),W-236*S,44*S,1.2f,White);
    if (!E->bActive || E->NoticeFor>0)
    {
        DrawRect(Ink,32*S,32*S,557*S,49*S);
        const FString Message=E->NoticeFor>0 ? E->Notice :
            FString::Printf(TEXT("%d INFECTED     /     Move to begin     /     F6 population"),E->Population);
        Print(Message,47*S,46*S,1.14f,Gold);
    }
    if (E->bDebug)
    {
        for (AStreetWalker* A:E->Crowd) if(IsValid(A) && A->Life>0 && FVector::DotProduct(A->GetActorLocation()-E->Hero->GetActorLocation(),E->Hero->GetActorForwardVector())>0)
        {
            const FVector Pos=Project(A->GetActorLocation()+FVector(0,0,112));
            Print(FString::Printf(TEXT("%s   %s  %d  /  %d"),*A->Tags[0].ToString(),*A->State,int(A->Life),A->Path.Num()),Pos.X-55*S,Pos.Y,.92f,Mint);
        }
        Print(FString::Printf(TEXT("HITS  %d / %d     DOWN  %d     MAX ACTIVE BODIES  %d"),E->Hits,E->Shots,E->Defeated,E->PhysicsPeak),32*S,115*S,1.13f,Gold);
    }
}

void AStreetEncounter::Test(float Dt)
{
#if !UE_BUILD_SHIPPING
    Timer+=Dt;
    auto* W=Crowd.IsEmpty()?nullptr:Crowd[0].Get();
    auto Snap=[](int Num){
        FScreenshotRequest::RequestScreenshot(FString::Printf(TEXT("Encounter_%02d.png"),Num),true,false);
    };
    auto Aim=[&](){
        const FVector Eye=Hero->GetFirstPersonCameraComponent()->GetComponentLocation();
        Hero->GetController()->SetControlRotation((W->GetActorLocation()+FVector(0,0,35)-Eye).Rotation());
    };
    if (Timer<1.f || (!IsValid(W) && (Stage<13 || Stage>=18))) return;
    if (Stage==0){Snap(0);Aim();bActive=true;}
    else if (Stage==1 && Timer>1.7f){Aim();Snap(1);}
    else if (Stage==2 && Timer>1.9f){Shot();Snap(2);}
    else if (Stage==3 && Timer>2.02f){Snap(3);Aim();}
    else if (Stage==4 && Timer>2.26f){Shot();Aim();}
    else if (Stage==5 && Timer>2.6f){Shot();Snap(4);}
    else if (Stage==6 && Timer>3.35f)
    {
        UE_LOG(LogTaipei,Display,TEXT("UE02 check hits=%d deaths=%d path=%d state=%s head=%s"),Hits,Defeated,W->Path.Num(),*W->State,*W->GetMesh()->GetSocketLocation("Head").ToString());
        if (Hits!=3 || Defeated!=1 || W->Path.Num()<2)
            UE_LOG(LogTaipei,Error,TEXT("UE02 lead encounter failed"));
        Snap(5); Reload();
    }
    else if (Stage==7 && Timer>4.65f){Snap(6);}
    else if (Stage==8 && Timer>6.9f)
    {
        UE_LOG(LogTaipei,Display,TEXT("UE02 check sleeping=%d reload=%d reserve=%d"),W->Sleeping,Rounds[0],Stock[0]);
        if (!W->Sleeping || Rounds[0]!=24 || Stock[0]!=93) UE_LOG(LogTaipei,Error,TEXT("UE02 settle or reload failed"));
        Switch(); Hero->GetController()->SetControlRotation(FRotator(-21,3,0));
    }
    else if (Stage==9 && Timer>7.8f){Snap(7);}
    else if (Stage==10 && Timer>8.21f){Shot();Snap(8);}
    else if (Stage==11 && Timer>8.87f){Snap(9);UE_LOG(LogTaipei,Display,TEXT("UE02 side=%d decals=%d"),Rounds[1],Marks.Num());}
    else if (Stage==12 && Timer>9.2f){ResetScene(6);bActive=true;Quiet=true;}
    else if (Stage==13 && Timer>10.4f)
    {
        Snap(10);for (AStreetWalker* Z:Crowd) DamageWalker(Z,161,FVector(1,0,.1));
    }
    else if (Stage==14 && Timer>11.45f){Snap(11);}
    else if (Stage==15 && Timer>11.9f){ResetScene(18);bActive=true;}
    else if (Stage==16 && Timer>14.0f)
    {
        int Paths=0,Detected=0;
        for (AStreetWalker* Z:Crowd){if(Z->Path.Num()>1) ++Paths;if(Z->Target.IsValid()) ++Detected;}
        UE_LOG(LogTaipei,Display,TEXT("UE02 population=%d paths=%d sight=%d peak=%d"),Living(),Paths,Detected,PhysicsPeak);
        if (!Paths || !Detected || PhysicsPeak!=5) UE_LOG(LogTaipei,Error,TEXT("UE02 crowd check failed"));
        Snap(12);
    }
    else if (Stage==17 && Timer>14.5f)
    {
        ResetScene(6);
        bActive=true;
        NoticeFor=0;
        AStreetWalker* Lead=Crowd[0];
        const FVector Here=Hero->GetActorLocation();
        Noise(Here,1200,true);
        Noise(Here+FVector(0,220,0),1400);
        if (Lead->State!=TEXT("FOOTSTEPS")) UE_LOG(LogTaipei,Error,TEXT("UE02 footstep priority failed"));
    }
    else if (Stage==18 && Timer>15.85f)
    {
        Noise(Hero->GetActorLocation(),1700);
        if (W->Target.Get()!=Hero || W->State!=TEXT("CHASE")) UE_LOG(LogTaipei,Error,TEXT("UE02 sight priority failed"));
        Aim();
    }
    else if (Stage==19 && Timer>16.23f){Shot();Snap(13);}
    else if (Stage==20 && Timer>16.38f){Snap(14);}
    else if (Stage==21 && Timer>17.08f){Snap(15);}
    else if (Stage==22 && Timer>17.5f && !FScreenshotRequest::IsScreenshotRequested())
    {
        ResetScene(1);
        Hero->GetController()->SetControlRotation(FRotator(67,0,0));
        Crowd[0]->SetActorRotation(FRotator::ZeroRotator);
        Quiet=true;
    }
    else if (Stage==23 && Timer>18.35f)
    {
        Shot();
        if (Shots!=1 || W->Memory>0) UE_LOG(LogTaipei,Error,TEXT("UE02 silent shot alerted walker"));
        Quiet=false;
    }
    else if (Stage==24 && Timer>18.73f)
    {
        Shot();
        if (Shots!=2 || W->State!=TEXT("NOISE")) UE_LOG(LogTaipei,Error,TEXT("UE02 noise investigation failed"));
        UE_LOG(LogTaipei,Display,TEXT("UE02 perception shots=%d heard=%s memory=%.1f"),Shots,*W->State,W->Memory);
    }
    else if (Stage==25 && Timer>19.1f) {FPlatformMisc::RequestExit(false);}
    else return;
    Stage++;
#endif
}
