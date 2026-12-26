using Test
using ReTestItems
using MacOSIOReport

# Hosted macOS VMs can expose IOKit without the physical CPU/GPU counters.
# Probe the raw groups independently of the merge and subscription code under test.
function has_live_channels()
    groups = (("Energy Model", nothing), ("CPU Stats", "CPU Core Performance States"),
              ("GPU Stats", "GPU Performance States"))
    for (group, subgroup) in groups
        channels = MacOSIOReport.cfio_copy_channels(group, subgroup)
        channels == C_NULL && continue
        try
            "IOReportChannels" in MacOSIOReport.cfdict_keys(channels) && return true
        finally
            MacOSIOReport.cfrelease(channels)
        end
    end
    return false
end

if Sys.isapple() && Sys.ARCH == :aarch64
    live = has_live_channels()
    if !live
        @info "No hardware counters available. Skipping live IOReport subscriptions."
        @test_throws "Failed to get channels in cfio_get_chan" MacOSIOReport.cfio_get_chan()
    end
    withenv("MACOSIOREPORT_TEST_CHANNELS" => string(live)) do
        ReTestItems.runtests(MacOSIOReport)
    end
else
    # The numerical helpers and interval clock do not require IOReport.
    ReTestItems.runtests(
        joinpath(@__DIR__, "helper_functions_test.jl"),
        joinpath(@__DIR__, "sample_time_test.jl"),
    )
end
