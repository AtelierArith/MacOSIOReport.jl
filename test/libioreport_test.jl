@testitem "libIOReport" begin
    using Test
    using MacOSIOReport: cfdict_keys, cfio_copy_channels, cfrelease

    @testset "cfio_copy_channels" begin
        ch = cfio_copy_channels("Invalid", "")
        try
            @test "IOReportChannels" ∉ cfdict_keys(ch)
        finally
            cfrelease(ch)
        end
    end
end

@testitem "live IOReport channels" skip=(get(ENV, "MACOSIOREPORT_TEST_CHANNELS", "true") == "false") begin
    using MacOSIOReport: CFArrayRef, IOReport, cfdict_keys, cfdict_get_val

    @testset "IOReport" begin
        ior = IOReport()

        @test "IOReportChannels" ∈ cfdict_keys(ior.chan)
        items::CFArrayRef = cfdict_get_val(
            ior.chan, "IOReportChannels"
        )

        nvalues = ccall(
            :CFArrayGetCount, Cint, (CFArrayRef,), items
        )
        @test nvalues ≥ 1
    end
end
