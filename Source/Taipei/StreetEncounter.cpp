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
#include "Misc/PackageName.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "Kismet/GameplayStatics.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "Sound/SoundWave.h"

namespace
{
    template<typename T> T* Art(const FString& Path)
    {
        const FString Asset=TEXT("/Game/Taipei/PrivateLibrary/")+Path+TEXT(".")+FPaths::GetCleanFilename(Path);
        return LoadObject<T>(nullptr,*Asset);
    }

    // Authored street coordinates in centimetres. Keep the spawn, stairs and side aisles walkable.
    const FVector2D Spots[]={
        {-2410,66},{-1870,109},{-1250,-49},{-655,267},{-1400,966},{-690,-526},
        {-1780,-957},{317,182},{-292,-851},{350,-1166},{-385,1040},{883,394},
        {1097,-56},{1516,287},{1750,-201},{1900,176},{-3415,-922},{-3920,-42}};
    const TCHAR* Roles[]={TEXT("Bystander"),TEXT("Office"),TEXT("Courier"),TEXT("Medic"),TEXT("Shop"),
        TEXT("Worker"),TEXT("Vendor"),TEXT("Office"),TEXT("Police"),TEXT("Market"),TEXT("Shop"),TEXT("Office"),
        TEXT("Bystander"),TEXT("Vendor"),TEXT("Worker"),TEXT("Police"),TEXT("Office"),TEXT("Shop")};
}

AStreetEncounter::AStreetEncounter()
{
    PrimaryActorTick.bCanEverTick=true;
    RootComponent=CreateDefaultSubobject<USceneComponent>(TEXT("Encounter"));
}

void AStreetEncounter::Start(ATaipeiCharacter* Player)
{
    Hero=Player;
    bTest=FParse::Param(FCommandLine::Get(),TEXT("EncounterTest"));
    if (!FPackageName::DoesPackageExist(TEXT("/Game/Taipei/PrivateLibrary/Encounter/Walker/Walker")))
    {
        UE_LOG(LogTaipei,Warning,TEXT("UE02 local encounter content missing"));Destroy();return;
    }
    auto* Camera=Hero->GetFirstPersonCameraComponent();
    EntryFov=Camera->FieldOfView;
    Hero->GetFirstPersonMesh()->SetVisibility(false);
    Camera->FirstPersonFieldOfView=87;
    Camera->FirstPersonScale=.58f;
    for (const FString Name:{FString(TEXT("Walker")),FString(TEXT("Visitor")),FString(TEXT("Field")),FString(TEXT("Side"))})
    {
        FString P=TEXT("Encounter/")+Name+TEXT("/")+Name;
        Bodies.Add(Art<USkeletalMesh>(P));
        Animations.Add(Art<UAnimSequence>(P+TEXT("_Anim")));
        if (!Bodies.Last() || !Animations.Last())
        {
            UE_LOG(LogTaipei, Error,TEXT("UE02 missing %s"),*P);Destroy();return;
        }
        if (Bodies.Num()<3) continue;
        auto* M=NewObject<USkeletalMeshComponent>(Hero);
        M->SetupAttachment(Camera);
        M->SetOnlyOwnerSee(true);
        M->SetCanEverAffectNavigation(false);
        M->FirstPersonPrimitiveType=EFirstPersonPrimitiveType::FirstPerson;
        M->SetCollisionEnabled(ECollisionEnabled::NoCollision);
        M->SetCastShadow(false);
        M->SetSkeletalMesh(Bodies.Last());
        M->RegisterComponent();
        M->PlayAnimation(Animations.Last(),false);
        M->SetPlayRate(0.f);
        Hands.Add(M);
    }
    Light=NewObject<UPointLightComponent>(Hero);
    Light->SetupAttachment(Camera);
    Light->SetAttenuationRadius(620);
    Light->SetLightColor(FLinearColor(1,.47f,.19f));
    Light->SetCastShadows(false);
    Light->SetIntensity(0);Light->RegisterComponent();
    Plane=LoadObject<UStaticMesh>(nullptr,TEXT("/Engine/BasicShapes/Plane.Plane"));
    Stone=Art<UStaticMesh>(TEXT("Street/Meshes/carton"));
    Aid=Art<UStaticMesh>(TEXT("Street/Meshes/first_aid"));
    Supply=Art<UStaticMesh>(TEXT("Street/Meshes/sack"));
    for (const TCHAR* N:{TEXT("Flash"),TEXT("Blood"),TEXT("Chip"),TEXT("Mist"),TEXT("Spray0"),TEXT("Spray1"),TEXT("Spray2")})
        FX.Add(N,Art<UMaterialInterface>(FString(TEXT("Encounter/FX/"))+N));
    for (const TCHAR* N:{TEXT("alert"),TEXT("hurt"),TEXT("down"),TEXT("shot"),TEXT("echo"),TEXT("shift"),TEXT("catch"),
        TEXT("click"),TEXT("impact"),TEXT("TT33_Fire"),TEXT("TT33_Mag_In"),TEXT("TT33_Mag_Out"),TEXT("TT33_Slide_Back"),TEXT("TT33_Slide_Forward")})
        Audio.Add(N,Art<USoundWave>(FString(TEXT("Encounter/Audio/"))+N));
    Flash=NewObject<UStaticMeshComponent>(Hero);
    Flash->SetupAttachment(Camera);
    Flash->SetStaticMesh(Plane);
    Flash->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    Flash->SetCastShadow(false);
    Flash->SetMaterial(0,FX[TEXT("Flash")]);
    Flash->FirstPersonPrimitiveType=EFirstPersonPrimitiveType::FirstPerson;
    Flash->SetVisibility(false);
    Flash->RegisterComponent();
    for (TActorIterator<AStaticMeshActor> It(GetWorld());It;++It)
    {
        UStaticMesh* M=It->GetStaticMeshComponent()->GetStaticMesh();
        if (!M) continue;
        const FName Name=M->GetFName();
        if (Name=="cone" || Name=="carton" || Name=="full_cone" || Name=="sack" || Name.ToString().StartsWith(TEXT("tw_plastic_chair")))
            Objects.Add(*It);
    }
    ResetScene(bTest?1:18);
    UE_LOG(LogTaipei,Display,TEXT("UE02 ready · %d props, %d actors, %d clips, %d sounds"),Objects.Num(),Crowd.Num(),Animations.Num(),Audio.Num());
}

void AStreetEncounter::ResetScene(int32 Number)
{
    for (AStreetWalker* A:Crowd) if (IsValid(A)) A->Destroy();
    for (UDecalComponent* M:Marks) if (IsValid(M)) M->DestroyComponent();
    for (UStaticMeshComponent* L:Loot) if (IsValid(L)) L->DestroyComponent();
    for (auto& E:Effects) if (IsValid(E.Mesh)) E.Mesh->DestroyComponent();
    for (AActor* A:Spent) if (IsValid(A)) {A->SetActorHiddenInGame(false);A->SetActorEnableCollision(true);}
    Crowd.Reset();Marks.Reset();Loot.Reset();Effects.Reset();Lit.Reset();Spent.Reset();Targets.Reset();
    Targets.Add(Hero);
    for (TActorIterator<AActor> It(GetWorld());It;++It)
        if (It->ActorHasTag(TEXT("Resistance")) || It->ActorHasTag(TEXT("Follower"))) Targets.Add(*It);
    Hero->Health=Hero->Stamina=100;
    Hero->GetCharacterMovement()->StopMovementImmediately();
    Hero->TeleportTo(FVector(-3270,114,105),FRotator(0,-3,0));
    if (auto* PC=Hero->GetController()) PC->SetControlRotation(FRotator(-3,-3,0));
    Population=FMath::Clamp(Number,0,18);
    Clock=0;ReloadAt=-1;Delay=0;Draw=.58f;FlashLeft=0;Materials=Defeated=Hits=Shots=0;Slot=0;
    Zoom=Kick=DamageFade=Death=0;Recoil=1;
    bActive=false; Quiet=false;
    Rounds[0]=24;Rounds[1]=10;Stock[0]=96;Stock[1]=60;
    for (int32 i=0;i<Population;++i)
    {
        FVector Spot(Spots[i].X,Spots[i].Y,102);
        const FRotator Face=(Hero->GetActorLocation()-Spot).GetSafeNormal2D().Rotation();
        FActorSpawnParameters Spawn;
        Spawn.SpawnCollisionHandlingOverride=ESpawnActorCollisionHandlingMethod::AdjustIfPossibleButAlwaysSpawn;
        auto* W=GetWorld()->SpawnActor<AStreetWalker>(Spot,Face,Spawn);
        if (!W) continue;
        W->GetCharacterMovement()->SetAvoidanceEnabled(true);
        W->Index=i;W->Home=W->Last=W->GetActorLocation();W->Rest=2+.4f*(i%6);
        W->Scan=.03f*i;W->Phase=.11f*i;W->TossDelay=3+.21f*i;
        W->Tags.Add(FName(Roles[i]));
        const int32 Style=i%3==1 ? 1 : 0;
        W->GetMesh()->SetSkeletalMesh(Bodies[Style]);
        W->GetMesh()->PlayAnimation(Animations[Style],true);
        W->GetMesh()->SetPlayRate(0);
        W->GetMesh()->SetPosition((i%8)*.122f,false);
        const FLinearColor Tones[]={FLinearColor(1,1,1),FLinearColor(.84f,.9f,1),FLinearColor(1,.7f,.53f),FLinearColor(.61f,.84f,.76f)};
        if (auto* Mat=W->GetMesh()->CreateDynamicMaterialInstance(0))
            Mat->SetVectorParameterValue(TEXT("Tint"),Tones[i%4]);
        Crowd.Add(W);
    }
    NoticeFor=0;Confirm=0;
}

void AStreetEncounter::Sound(FString Id,float Volume,float Pitch,AStreetWalker* Voice)
{
    USoundWave* Wave=Audio.FindRef(Id);
    if (!Wave) return;
    Pitch*=FMath::FRandRange(.965f,1.035f);
    if (Voice)
    {
        float Range=FVector::Dist(Voice->GetActorLocation(),Hero->GetActorLocation());
        if (Range<2150) UGameplayStatics::PlaySoundAtLocation(this,Wave,Voice->GetActorLocation(),
            Volume*FMath::Clamp(410.f/FMath::Max(Range,410.f),0.f,1.f),Pitch*(.85f+.08f*(Voice->Index%4)));
    }
    else UGameplayStatics::PlaySound2D(this,Wave,Volume,Pitch);
}

int32 AStreetEncounter::Living() const
{
    int32 Count=0;
    for (AStreetWalker* W:Crowd) if (IsValid(W) && W->Life>0) ++Count;
    return Count;
}

void AStreetEncounter::Hint(const FString& S)
{
    Notice=S;NoticeFor=2.9f;
}

void AStreetEncounter::HurtPlayer(float Damage)
{
    Hero->Health=FMath::Max(0.f,Hero->Health-Damage);
    DamageFade=.47f;
    Sound(TEXT("impact"),.38f,.7f);
}

void AStreetEncounter::DamageWalker(AStreetWalker* W,float Amount,FVector Direction,FName Bone)
{
    if (!IsValid(W) || W->Life<=0) return;
    W->Life-=Amount;
    if (Amount>=12) W->Hurt=.29f;
    if (W->Life>0)
    {
        if (Amount>=12) Sound(TEXT("hurt"),.7f,1,W);
        return;
    }
    ++Defeated;
    W->State=TEXT("DOWN");
    Sound(TEXT("down"),.62f,.86f,W);
    W->GetCharacterMovement()->DisableMovement();
    W->GetCapsuleComponent()->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    auto* M=W->GetMesh();
    M->SetCollisionProfileName(TEXT("Ragdoll"));
    M->SetCollisionResponseToChannel(ECC_Pawn,ECR_Ignore);
    M->SetCollisionResponseToChannel(ECC_Visibility,ECR_Ignore);
    M->SetCollisionResponseToChannel(ECC_PhysicsBody,ECR_Ignore);
    M->SetSimulatePhysics(true);
    M->WakeAllRigidBodies();
    M->AddImpulseToAllBodiesBelow(Direction.GetSafeNormal()*(Amount>130 ? 630.f : 178.f)+FVector(0,0,Amount>130?316:52),NAME_None,true,true);
    int Count=0; AStreetWalker* Oldest=nullptr;
    for (AStreetWalker* A:Crowd) if (IsValid(A) && A->Life<=0 && !A->Sleeping)
    {
        ++Count;
        if (A!=W && (!Oldest || A->Age>Oldest->Age)) Oldest=A;
    }
    if (Count>5 && Oldest)
    {
        // A simultaneous burst must not freeze a standing pose in mid-air.
        if (Oldest->Age<.65f) Oldest->Destroy();
        else Oldest->Freeze();
        --Count;
    }
    PhysicsPeak=FMath::Max(Count,PhysicsPeak);
    UE_LOG(LogTaipei,Display,TEXT("UE02 death %d bone=%s physics=%d active=%d"),W->Index,*Bone.ToString(),M->IsAnySimulatingPhysics(),Count);
    FHitResult Ground;
    FVector P=W->GetActorLocation();
    if (GetWorld()->LineTraceSingleByObjectType(Ground,P,P-FVector(0,0,300),FCollisionObjectQueryParams(ECC_WorldStatic)))
    {
        bool Medic=W->ActorHasTag(TEXT("Medic"));
        if (Medic || W->ActorHasTag(TEXT("Vendor")) || W->Index%3==0 || W->ActorHasTag(TEXT("Police")) || W->ActorHasTag(TEXT("Courier")) || W->ActorHasTag(TEXT("Worker")))
        {
            UStaticMeshComponent* L=NewObject<UStaticMeshComponent>(this);
            L->SetStaticMesh(Medic?Aid:Supply); L->SetCanEverAffectNavigation(false);
            L->SetCollisionEnabled(ECollisionEnabled::NoCollision);L->SetWorldScale3D(FVector(.48));
            L->SetWorldLocation(Ground.ImpactPoint+FVector(20,13,2));
            L->ComponentTags.Add(W->Tags[0]); L->RegisterComponent();Loot.Add(L);
        }
        Mark(TEXT("Blood"),Ground,67);
    }
}
