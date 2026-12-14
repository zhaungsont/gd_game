#include "StreetImportLibrary.h"
#include "Engine/SkeletalMesh.h"
#include "PhysicsEngine/PhysicsAsset.h"
#if WITH_EDITOR
#include "AssetRegistry/AssetRegistryModule.h"
#include "PhysicsAssetUtils.h"
#endif

int32 UStreetImportLibrary::FitWalkerPhysics(USkeletalMesh* Mesh)
{
#if WITH_EDITOR
    if (!Mesh) return 0;
    if (const UPhysicsAsset* Existing = Mesh->GetPhysicsAsset()) return Existing->SkeletalBodySetups.Num();
    const FString PackageName = Mesh->GetOutermost()->GetName() + TEXT("_Bodies");
    if (FPackageName::DoesPackageExist(PackageName)) return 0;
    UPhysicsAsset* Asset = NewObject<UPhysicsAsset>(CreatePackage(*PackageName),
        FName(*(Mesh->GetName()+TEXT("_Bodies"))), RF_Public | RF_Standalone | RF_Transactional);
    FPhysAssetCreateParams Params;
    Params.MinBoneSize = 5.f;
    Params.bBodyForAll = true;
    Params.bIncludeChildBones = false;
    FText Error;
    if (!FPhysicsAssetUtils::CreateFromSkeletalMesh(Asset, Mesh, Params, Error, true)) return 0;
    Asset->MarkPackageDirty();
    Mesh->MarkPackageDirty();
    FAssetRegistryModule::AssetCreated(Asset);
    return Asset->SkeletalBodySetups.Num();
#else
    return 0;
#endif
}
