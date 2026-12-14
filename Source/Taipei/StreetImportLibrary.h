#pragma once

#include "CoreMinimal.h"
#include "Kismet/BlueprintFunctionLibrary.h"
#include "StreetImportLibrary.generated.h"

UCLASS()
class UStreetImportLibrary : public UBlueprintFunctionLibrary
{
    GENERATED_BODY()
public:
    UFUNCTION(BlueprintCallable, Category="Taipei|Import")
    static int32 FitWalkerPhysics(USkeletalMesh* Mesh);
};
