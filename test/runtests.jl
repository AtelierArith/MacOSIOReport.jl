using Test
using ReTestItems
using MacOSIOReport

if Sys.isapple() && Sys.ARCH == :aarch64
    ReTestItems.runtests(MacOSIOReport)
else
    # The numerical helpers and interval clock do not require IOReport.
    ReTestItems.runtests(
        joinpath(@__DIR__, "helper_functions_test.jl"),
        joinpath(@__DIR__, "sample_time_test.jl"),
    )
end
