using Test
include("../scripts/score_runs.jl")

@testset "Committed run evidence" begin
    root = RunScoring.RUNS
    record, outputs = RunScoring.score_runs(root)
    saved = RunScoring.JSON.parsefile(joinpath(root, "run_record.json"))
    for (run, original) in zip(record["runs"], saved["runs"])
        for (key, metric) in run["metrics"]
            expected = original["metrics"][key]
            @test metric["unit"] == expected["unit"]
            @test metric["value"] ≈ expected["value"]
        end
    end
    for (name, table) in outputs
        csv = RunScoring.readrun(root, name)
        @test propertynames(csv) == collect(keys(table))
        for column in keys(table)
            @test all(isapprox.(getproperty(csv, column), table[column]))
        end
    end
end
