// Copyright Epic Games, Inc. All Rights Reserved.
// Use of this file is governed by the Unreal Engine End User License Agreement in LICENSE.txt (https://www.unrealengine.com/eula), unless a custom license from Epic governs your use.

#include "TaipeiCharacter.h"
#include "StreetEncounter.h"
#include "Animation/AnimInstance.h"
#include "Camera/CameraComponent.h"
#include "Components/CapsuleComponent.h"
#include "Components/SkeletalMeshComponent.h"
#include "EnhancedInputComponent.h"
#include "InputActionValue.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "Taipei.h"
#include "EngineUtils.h"
#include "Engine/DirectionalLight.h"
#include "Engine/ExponentialHeightFog.h"
#include "Engine/SkyLight.h"
#include "Engine/Engine.h"
#include "Engine/GameViewportClient.h"
#include "Components/LightComponent.h"
#include "Components/SkyLightComponent.h"
#include "Components/ExponentialHeightFogComponent.h"
#include "UnrealClient.h"
#include "Sound/SoundWave.h"
#include "Misc/PackageName.h"
#include "Kismet/GameplayStatics.h"
#include "GameFramework/PlayerController.h"

ATaipeiCharacter::ATaipeiCharacter()
{
	PrimaryActorTick.bCanEverTick = true;
    GetCharacterMovement()->GetNavAgentPropertiesRef().bCanCrouch = true;
    // Set size for collision capsule
	GetCapsuleComponent()->InitCapsuleSize(55.f, 96.0f);
	
	// Create the first person mesh that will be viewed only by this character's owner
	FirstPersonMesh = CreateDefaultSubobject<USkeletalMeshComponent>(TEXT("First Person Mesh"));

	FirstPersonMesh->SetupAttachment(GetMesh());
	FirstPersonMesh->SetOnlyOwnerSee(true);
	FirstPersonMesh->FirstPersonPrimitiveType = EFirstPersonPrimitiveType::FirstPerson;
	FirstPersonMesh->SetCollisionProfileName(FName("NoCollision"));

	// Create the Camera Component	
	FirstPersonCameraComponent = CreateDefaultSubobject<UCameraComponent>(TEXT("First Person Camera"));
	FirstPersonCameraComponent->SetupAttachment(FirstPersonMesh, FName("head"));
	FirstPersonCameraComponent->SetRelativeLocationAndRotation(FVector(-2.8f, 5.89f, 0.0f), FRotator(0.0f, 90.0f, -90.0f));
	FirstPersonCameraComponent->bUsePawnControlRotation = true;
	FirstPersonCameraComponent->bEnableFirstPersonFieldOfView = true;
	FirstPersonCameraComponent->bEnableFirstPersonScale = true;
	FirstPersonCameraComponent->FirstPersonFieldOfView = 70.0f;
	FirstPersonCameraComponent->FirstPersonScale = 0.6f;

	// configure the character comps
	GetMesh()->SetOwnerNoSee(true);
	GetMesh()->FirstPersonPrimitiveType = EFirstPersonPrimitiveType::WorldSpaceRepresentation;

	GetCapsuleComponent()->SetCapsuleSize(34.0f, 96.0f);

	// Configure character movement
	GetCharacterMovement()->BrakingDecelerationFalling = 1500.0f;
	GetCharacterMovement()->AirControl = 0.5f;
}

void ATaipeiCharacter::SetupPlayerInputComponent(UInputComponent* PlayerInputComponent)
{	
	// Set up action bindings
	if (UEnhancedInputComponent* EnhancedInputComponent = Cast<UEnhancedInputComponent>(PlayerInputComponent))
	{
		// Jumping
		EnhancedInputComponent->BindAction(JumpAction, ETriggerEvent::Started, this, &ATaipeiCharacter::DoJumpStart);
		EnhancedInputComponent->BindAction(JumpAction, ETriggerEvent::Completed, this, &ATaipeiCharacter::DoJumpEnd);

		// Moving
		EnhancedInputComponent->BindAction(MoveAction, ETriggerEvent::Triggered, this, &ATaipeiCharacter::MoveInput);

		// Looking/Aiming
		EnhancedInputComponent->BindAction(LookAction, ETriggerEvent::Triggered, this, &ATaipeiCharacter::LookInput);
		EnhancedInputComponent->BindAction(MouseLookAction, ETriggerEvent::Triggered, this, &ATaipeiCharacter::LookInput);
	}
	else
	{
		UE_LOG(LogTaipei, Error, TEXT("'%s' Failed to find an Enhanced Input Component! This template is built to use the Enhanced Input system. If you intend to use the legacy system, then you will need to update this C++ file."), *GetNameSafe(this));
	}
}


void ATaipeiCharacter::MoveInput(const FInputActionValue& Value)
{
	// get the Vector2D move axis
	FVector2D MovementVector = Value.Get<FVector2D>();

	// pass the axis values to the move input
	DoMove(MovementVector.X, MovementVector.Y);

}

void ATaipeiCharacter::LookInput(const FInputActionValue& Value)
{
	// get the Vector2D look axis
	FVector2D LookAxisVector = Value.Get<FVector2D>();

	// pass the axis values to the aim input
	DoAim(LookAxisVector.X, LookAxisVector.Y);

}

void ATaipeiCharacter::DoAim(float Yaw, float Pitch)
{
	if (GetController())
	{
		// pass the rotation inputs
		AddControllerYawInput(Yaw);
		AddControllerPitchInput(Pitch);
	}
}

void ATaipeiCharacter::DoMove(float Right, float Forward)
{
	if (GetController())
	{
		// pass the move inputs
		AddMovementInput(GetActorRightVector(), Right);
		AddMovementInput(GetActorForwardVector(), Forward);
	}
}

void ATaipeiCharacter::DoJumpStart()
{
    if (!bStreet) { Jump(); return; }
    if (bIsCrouched) return;
    auto* M = GetCharacterMovement();
    if (M->IsMovingOnGround())
    {
        Jump();
        LastFloor = -1;
    }
    else if (GetWorld()->GetTimeSeconds() - LastFloor <= .1 && M->Velocity.Z <= 0)
    {
        LaunchCharacter(FVector(0,0,M->JumpZVelocity), false, true);
        LastFloor = -1;
    }
    else BufferedJump = GetWorld()->GetTimeSeconds();
}

void ATaipeiCharacter::DoJumpEnd()
{
	// pass StopJumping to the character
	StopJumping();
}

void ATaipeiCharacter::BeginPlay()
{
    Super::BeginPlay();
    bStreet = GetWorld()->GetMapName().Contains(TEXT("L_Taipei"));
    if (!bStreet) return;
    auto* M = GetCharacterMovement();
    M->GetNavAgentPropertiesRef().bCanCrouch = true;
    M->SetCrouchedHalfHeight(61.f);
    M->MaxWalkSpeedCrouched = 160.f;
    M->MaxWalkSpeed = RunSpeed;
    M->GravityScale = 1.6f;
    M->JumpZVelocity = 565.f;
    SetWeather(0);
    for (const TCHAR* Name : {TEXT("run_a"), TEXT("run_b"), TEXT("sprint_a"), TEXT("sprint_b")})
    {
        const FString Path = FString(TEXT("/Game/Taipei/PrivateLibrary/Street/Audio/")) + Name;
        if (FPackageName::DoesPackageExist(Path))
        {
            Steps.Add(LoadObject<USoundWave>(nullptr, *(Path + TEXT(".") + Name)));
        }
    }
    HighestZ = GetActorLocation().Z;
    if (!FParse::Param(FCommandLine::Get(), TEXT("StreetCapture")) &&
        !FParse::Param(FCommandLine::Get(), TEXT("StreetOnly")))
    {
        if (auto* Encounter=GetWorld()->SpawnActor<AStreetEncounter>()) Encounter->Start(this);
    }
#if !UE_BUILD_SHIPPING
    if (FParse::Param(FCommandLine::Get(),TEXT("StreetCapture"))) CaptureFrame = 0;
#endif
}

void ATaipeiCharacter::Landed(const FHitResult& Hit)
{
    if (bStreet)
    {
        const double Drop = (HighestZ - GetActorLocation().Z)*.01;
        Health = FMath::Max(0.f,Health-10.f*FMath::Max(0,FMath::FloorToInt(Drop-3+.01)));
        HighestZ = GetActorLocation().Z;
    }
    Super::Landed(Hit);
}

void ATaipeiCharacter::Tick(float Dt)
{
    Super::Tick(Dt);
    if (!bStreet) return;
    APlayerController* PC = Cast<APlayerController>(GetController());
    if (!PC || !PC->IsLocalController()) return;
    auto* M = GetCharacterMovement();
    if (CaptureFrame>=0) UpdateCapture();
    if (PC->WasInputKeyJustPressed(EKeys::One)) SetWeather(0);
    if (PC->WasInputKeyJustPressed(EKeys::Two)) SetWeather(1);
    if (PC->WasInputKeyJustPressed(EKeys::Three)) SetWeather(2);
    if (PC->WasInputKeyJustPressed(EKeys::F4)) bDiagnostics = !bDiagnostics;
    if (bDiagnostics && GEngine)
        GEngine->AddOnScreenDebugMessage(24001,.1f,FColor::White,FString::Printf(
            TEXT("TAIPEI  /  HP %.0f   STAMINA %.0f   %.1f m/s   %.1f ms"),Health,Stamina,GetVelocity().Size2D()*.01,Dt*1000));
    if (PC->WasInputKeyJustPressed(EKeys::F5) || GetActorLocation().Z<-450)
    {
        M->StopMovementImmediately();
        M->SetMovementMode(MOVE_Walking);
        TeleportTo(FVector(-3270,114,105),FRotator(0,-2.8,0));
        PC->SetControlRotation(FRotator(-3,-2.8,0));
        Health=Stamina=100;
        HighestZ=105;
        return;
    }
    if (M->IsMovingOnGround())
    {
        LastFloor=GetWorld()->GetTimeSeconds();
        HighestZ=GetActorLocation().Z;
        if (LastFloor-BufferedJump<=.1) { BufferedJump=-1; Jump(); }
    }
    else HighestZ=FMath::Max(HighestZ,GetActorLocation().Z);
    if (PC->IsInputKeyDown(EKeys::LeftControl)) Crouch(); else UnCrouch();
    if (Stamina>=20) bExhausted=false;
    bool Sprint=PC->IsInputKeyDown(EKeys::LeftShift) && !bIsCrouched && !bExhausted;
    M->MaxWalkSpeed=Sprint ? SprintSpeed : (PC->IsInputKeyDown(EKeys::LeftAlt) ? 280.f : RunSpeed);
    if (M->IsMovingOnGround() && !bIsCrouched && Steps.Num() == 4 && GetVelocity().Size2D() > 40)
    {
        DistanceToStep -= GetVelocity().Size2D() * Dt;
        if (DistanceToStep <= 0)
        {
            LeadFoot ^= 1;
            UGameplayStatics::PlaySound2D(this, Steps[(Sprint ? 2 : 0) + LeadFoot],
                Sprint ? .55f : .39f, FMath::FRandRange(.95f,1.05f));
            DistanceToStep = Sprint ? 202.f : FMath::Clamp(M->MaxWalkSpeed * .285f,111.f,176.f);
        }
    }
    if (Sprint && GetVelocity().Size2D()>10)
    {
        Stamina=FMath::Max(0.f,Stamina-12.5f*Dt);
        bExhausted=Stamina<=0;
        Recovery=1.f;
    }
    else if (Recovery>0) Recovery-=Dt;
    else Stamina=FMath::Min(100.f,Stamina+20.f*Dt);
}

void ATaipeiCharacter::SetWeather(int32 Mode)
{
    const bool Night=Mode==1;
    const bool Cloudy=Mode==2;
    // Hold an exposure for each lighting study so the sky and shopfronts cannot pump it.
    FPostProcessSettings& PP = FirstPersonCameraComponent->PostProcessSettings;
    PP.bOverride_AutoExposureMinBrightness = PP.bOverride_AutoExposureMaxBrightness = true;
    PP.AutoExposureMinBrightness = PP.AutoExposureMaxBrightness = Night ? -.65f : Cloudy ? .53f : .42f;
    PP.bOverride_AutoExposureBias = true;
    PP.AutoExposureBias = 0.f;
    PP.bOverride_BloomIntensity = true;
    PP.BloomIntensity = Night ? .47f : .26f;
    PP.bOverride_MotionBlurAmount = true;
    PP.MotionBlurAmount = .08f;
    PP.bOverride_ColorSaturation = true;
    PP.ColorSaturation = FVector4(1,1,1,.87f);
    PP.bOverride_VignetteIntensity = true;
    PP.VignetteIntensity = .42f;
    for (TActorIterator<ADirectionalLight> It(GetWorld());It;++It)
    {
        It->SetActorRotation(FRotator(Night ? -36 : Cloudy ? -69 : -28,177,0));
        auto* Sun=It->GetLightComponent();
        Sun->SetIntensity(Night ? .38f : Cloudy ? 4.5f : 15.f);
        Sun->SetLightColor(Night ? FLinearColor(.24f,.39f,1) : Cloudy ? FLinearColor(.82f,.88f,1) : FLinearColor(1,.69f,.395f));
    }
    for (TActorIterator<ASkyLight> It(GetWorld());It;++It)
        It->GetLightComponent()->SetIntensity(Night ? 1.45f : Cloudy ? 2.45f : 2.15f);
    for (TActorIterator<AExponentialHeightFog> It(GetWorld());It;++It)
        It->GetComponent()->SetFogDensity(Night ? .035f : Cloudy ? .061f : .023f);
}

void ATaipeiCharacter::UpdateCapture()
{
#if !UE_BUILD_SHIPPING
    static const FVector Stops[] = { {-3270,114,102}, {-2760,951,120}, {-716,-85,104}, {-3270,114,102}, {-3270,114,102}, {1660,213,103}, {-1204,598,102}, {-1204,598,102} };
    static const FRotator Angles[] = { {-3,-3,0}, {-4,-6,0}, {2,1,0}, {-3,-3,0}, {-3,-3,0}, {12,20,0}, {13,104,0}, {1,175,0} };
    if (CaptureFrame==2)
    {
        // The last two angles share the clear spot beside the cargo.
        if (CaptureIndex == 0 || Stops[CaptureIndex] != Stops[CaptureIndex-1])
        {
            if (!TeleportTo(Stops[CaptureIndex], Angles[CaptureIndex]))
            {
                UE_LOG(LogTaipei, Error, TEXT("Street capture stop %d is obstructed"), CaptureIndex);
                CaptureFrame = -1;
                FPlatformMisc::RequestExit(false);
                return;
            }
        }
        GetController()->SetControlRotation(Angles[CaptureIndex]);
        SetWeather(CaptureIndex==3 || CaptureIndex==6 ? 1 : CaptureIndex==4 || CaptureIndex==7 ? 2 : 0);
    }
    if (CaptureFrame>=70 && CaptureFrame<170) SampleTimes.Add(GetWorld()->GetDeltaSeconds()*1000);
    if (++CaptureFrame==172)
    {
        FScreenshotRequest::RequestScreenshot(FString::Printf(TEXT("Taipei_%d.png"),CaptureIndex),false,false);
        UE_LOG(LogTaipei,Display,TEXT("Street view %d at %s"),CaptureIndex,*GetActorLocation().ToString());
    }
    if (CaptureFrame>188 && !FScreenshotRequest::IsScreenshotRequested())
    {
        SampleTimes.Sort();
        if (SampleTimes.Num() == 100)
            UE_LOG(LogTaipei, Display, TEXT("View %d frame time median %.2f ms, p95 %.2f ms"), CaptureIndex, SampleTimes[49], SampleTimes[94]);
        SampleTimes.Reset();
        CaptureFrame=0;
        if (++CaptureIndex>=static_cast<int32>(UE_ARRAY_COUNT(Stops)))
        {
            CaptureFrame=-1;
            FPlatformMisc::RequestExit(false);
        }
    }
#endif
}
