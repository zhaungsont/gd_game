#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "GameFramework/HUD.h"
#include "StreetEncounter.generated.h"

class ATaipeiCharacter;
class AStreetEncounter;
class USoundWave;
class UPointLightComponent;
class UDecalComponent;
class UAnimSequence;

UCLASS()
class AStreetWalker : public ACharacter
{
    GENERATED_BODY()
public:
    AStreetWalker();
    int32 Index = 0;
    float Life = 100, Scan = 0, Memory = 0, StepMemory = 0, Swing = 0, Attack = 0, Hurt = 0;
    float Phase = 0, Repath = 0, Rest = 0, Age = 0, Still = 0, TossDelay = 0, Burning = 0, BurnPulse = 0;
    bool Sleeping = false, HitDone = false, Throwing = false;
    FVector Last, Home, PathEnd;
    TArray<FVector> Path;
    int32 Point = 0;
    TWeakObjectPtr<AActor> Target;
    TWeakObjectPtr<AActor> Debris;
    FString State = TEXT("IDLE");
    void Freeze();
    void MoveToward(const FVector& P, float Speed, float Dt);
    void Advance(AStreetEncounter& Scene, float Dt);
};

USTRUCT()
struct FStreetEffect
{
    GENERATED_BODY()
    UPROPERTY() TObjectPtr<UStaticMeshComponent> Mesh;
    FVector Velocity;
    float Left = 0, Span = 0, Width = 0, Spin = 0;
    bool bRock = false;
};

UCLASS()
class AStreetEncounter : public AActor
{
    GENERATED_BODY()
public:
    AStreetEncounter();
    virtual void Tick(float Dt) override;
    void Start(ATaipeiCharacter* Player);
    void ResetScene(int32 Number);
    void Shot();
    void Reload();
    void Switch();
    void Sound(FString Id, float Volume, float Pitch=1, AStreetWalker* Voice=nullptr);
    void Noise(FVector P, float Radius, bool Step=false);
    void HurtPlayer(float Damage);
    void DamageWalker(AStreetWalker* W, float Amount, FVector Direction, FName Bone=NAME_None);
    void Mark(FString Id, const FHitResult& Hit, float Size);
    void Splash(FString Id, FVector P, FVector V, float Size, float Life, bool bRock=false);
    void Animate(float Dt);
    void Test(float Dt);
    bool Visible(AStreetWalker* W,AActor* Candidate) const;
    bool ValidTarget(AActor* Candidate) const;
    void Burst(AActor* Source);
    void Throw(AStreetWalker* W);
    int32 Living() const;
    UPROPERTY() TObjectPtr<ATaipeiCharacter> Hero;
    UPROPERTY() TArray<TObjectPtr<AStreetWalker>> Crowd;
    UPROPERTY() TArray<TObjectPtr<AActor>> Targets;
    UPROPERTY() TArray<TObjectPtr<AActor>> Objects;
    UPROPERTY() TArray<TObjectPtr<USkeletalMesh>> Bodies;
    UPROPERTY() TArray<TObjectPtr<UAnimSequence>> Animations;
    UPROPERTY() TArray<TObjectPtr<USkeletalMeshComponent>> Hands;
    UPROPERTY() TMap<FString,TObjectPtr<USoundWave>> Audio;
    UPROPERTY() TMap<FString,TObjectPtr<UMaterialInterface>> FX;
    UPROPERTY() TArray<FStreetEffect> Effects;
    UPROPERTY() TArray<TObjectPtr<UDecalComponent>> Marks;
    UPROPERTY() TArray<TObjectPtr<UStaticMeshComponent>> Loot;
    UPROPERTY() TObjectPtr<UStaticMesh> Plane;
    UPROPERTY() TObjectPtr<UStaticMesh> Stone;
    UPROPERTY() TObjectPtr<UStaticMesh> Aid;
    UPROPERTY() TObjectPtr<UStaticMesh> Supply;
    UPROPERTY() TObjectPtr<UPointLightComponent> Light;
    UPROPERTY() TObjectPtr<UStaticMeshComponent> Flash;
    TMap<AActor*,float> Lit;
    TSet<AActor*> Spent;
    int32 Slot=0, Rounds[2]={24,10}, Stock[2]={96,60}, Capacity[2]={24,10};
    int32 Defeated=0, Population=18, Shots=0, Hits=0, PhysicsPeak=0;
    float Clock=0, Kick=0, Zoom=0, FlashLeft=0, Delay=0, ReloadAt=-1, Draw=0, Recoil=1;
    float Confirm=0, DamageFade=0, Steps=0, Alert=0, EntryFov=90, Timer=0, Death=0;
    int32 Materials=0;
    bool bNavigationChecked=false;
    bool bActive=false, Quiet=false, Aimed=false, bDebug=false, bTest=false;
    FString Notice;
    float NoticeFor=0;
    int32 Stage=0;
    void Hint(const FString& S);
};

UCLASS()
class AStreetHUD : public AHUD
{
    GENERATED_BODY()
public:
    UPROPERTY() TObjectPtr<AStreetEncounter> Encounter;
    virtual void DrawHUD() override;
};
