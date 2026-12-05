#pragma once

#include <FastSIMD/Utility/ArchDetect.h>
#include <FastSIMD/Utility/FeatureSetList.h>

namespace FastSIMD
{
namespace FastSIMD_FastNoise
{
using CompiledFeatureSets = FeatureSetList<0
#if FASTSIMD_CURRENT_ARCH_IS( X86 )
,FastSIMD::FeatureSet::SSE2
#endif
#if FASTSIMD_CURRENT_ARCH_IS( X86 )
,FastSIMD::FeatureSet::SSE41
#endif
#if FASTSIMD_CURRENT_ARCH_IS( X86 )
,FastSIMD::FeatureSet::AVX2
#endif
#if FASTSIMD_CURRENT_ARCH_IS( X86 )
,FastSIMD::FeatureSet::AVX512
#endif
#if FASTSIMD_CURRENT_ARCH_IS( ARM )
,FastSIMD::FeatureSet::NEON
#endif
#if FASTSIMD_CURRENT_ARCH_IS( ARM )
,FastSIMD::FeatureSet::AARCH64
#endif
>;
}
}
