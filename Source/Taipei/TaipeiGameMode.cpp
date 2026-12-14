// Copyright Epic Games, Inc. All Rights Reserved.
// Use of this file is governed by the Unreal Engine End User License Agreement in LICENSE.txt (https://www.unrealengine.com/eula), unless a custom license from Epic governs your use.

#include "TaipeiGameMode.h"

#include "Taipei.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
#include "Engine/StaticMeshActor.h"
#include "Engine/World.h"
#include "Misc/PackageName.h"
#include "Materials/MaterialInterface.h"

ATaipeiGameMode::ATaipeiGameMode() = default;

void ATaipeiGameMode::BeginPlay()
{
    Super::BeginPlay();

#if !UE_BUILD_SHIPPING
    // UE00 only. The local asset is optional and never referenced by the shared level.
    UWorld* World = GetWorld();
    if (!World->GetMapName().EndsWith(TEXT("Lvl_FirstPerson")))
    {
        return;
    }

    const FString Package = TEXT("/Game/Taipei/PrivateLibrary/UE00/tw_recycling_bins");
    if (!FPackageName::DoesPackageExist(Package))
    {
        UE_LOG(LogTaipei, Display, TEXT("UE00: local recycling fixture unavailable, using the base course."));
        return;
    }
    UStaticMesh* Mesh = LoadObject<UStaticMesh>(nullptr, *(Package + TEXT(".tw_recycling_bins")));
    if (!Mesh)
    {
        return;
    }

    // The template starts at (0, 0, 302), facing +X. Anchor the base to the walkable floor.
    const FVector Top(350, 80, 378);
    FHitResult Floor;
    if (!World->LineTraceSingleByChannel(Floor, Top, Top - FVector(0, 0, 600), ECC_WorldStatic))
    {
        UE_LOG(LogTaipei, Warning, TEXT("UE00: couldn't locate the test floor."));
        return;
    }

    const FVector Location = Floor.ImpactPoint - FVector(0, 0, Mesh->GetBoundingBox().Min.Z);
    AStaticMeshActor* Fixture = World->SpawnActor<AStaticMeshActor>(Location, FRotator(0, 90, 0));
    if (Fixture)
    {
        UStaticMeshComponent* Component = Fixture->GetStaticMeshComponent();
        Component->SetMobility(EComponentMobility::Movable);
        Component->SetStaticMesh(Mesh);
        Component->SetCollisionProfileName(TEXT("BlockAllDynamic"));
        Fixture->Tags.Add(TEXT("UE00Recycling"));
        UE_LOG(LogTaipei, Display, TEXT("UE00: recycling fixture at %s, material %s"),
            *Location.ToString(), *GetNameSafe(Component->GetMaterial(0)));
    }
#endif
}
