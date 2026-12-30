module RunScoring

using CSV, JSON, Test

const RUNS = joinpath(@__DIR__, "..", "runs")
readrun(root, name) = CSV.File(joinpath(root, "$name.csv"); types=Float64, strict=true)

function score_runs(root=RUNS)
    record = JSON.parsefile(joinpath(root, "run_record.json"))
    metrics = Dict(r["id"] => r["metrics"] for r in record["runs"])
    outputs = Dict{String, NamedTuple}()
    function metric(run, key, value, unit="")
        @test isfinite(value)
        metrics[run][key] = Dict("value" => value, "unit" => unit)
        return value
    end

    function score(name, road, prediction, position)
        time = road.timestamp
        @test length(time) == 1001
        @test all(isapprox.(time, 0:0.01:10; rtol=1e-9))
        reference = road.driver_a_truth
        error = prediction .- reference
        position_mm = 1000 .* (position .- road.driver_s_truth)
        # Each prefix contributes to the RMS over the full road.
        accumulated = sqrt.(accumulate(+, abs2.(error)) ./ length(time))
        outputs[name] = (; time, reference, prediction, error, accumulated, position_mm)
        metric(name, "position", sqrt(sum(abs2, position_mm) / length(time)), "mm")
        return metric(name, "rmse", last(accumulated), "m/s²")
    end

    road = readrun(root, "road")
    trial = readrun(root, "candidate_road")
    for column in (:timestamp, :road_s, :driver_a_truth, :driver_a_linear)
        @test getproperty(road, column) == getproperty(trial, column)
    end
    linear = score("linear", road, road.driver_a_linear, road.driver_s_linear)
    adam = score("neural", road, road.driver_a_nn, road.driver_s_nn)
    candidate = score("candidate", trial, trial.driver_a_nn, trial.driver_s_nn)
    @test 0 < adam < linear / 2
    @test candidate < adam
    @test metrics["candidate"]["position"]["value"] > metrics["neural"]["position"]["value"]
    metric("linear", "limit", linear / 2, "m/s²")
    metric("neural", "reduction", 100 * (1 - adam / linear), "%")
    metric("candidate", "change", 100 * (candidate / adam - 1), "%")

    log = read(joinpath(root, "diagnostics.txt"), String)
    extract(pattern) = parse(Float64, match(pattern, log)[1])
    gradient = metric("candidate", "gradient", extract(r"g_residual=([0-9.e+-]+)"))
    metric("candidate", "loss", extract(r"objective=([0-9.e+-]+)"))
    metric("candidate", "steps", extract(r"OptimizationStats\((\d+)"))
    @test occursin("optimization_retcode=MaxIters", log)
    @test gradient > 1e-8

    function training(name)
        data = readrun(root, name)
        @test first(data).iteration == 1
        @test first(data).elapsed == 0
        row = only(r for r in data if r.iteration == 300)
        metric(name, "elapsed", row.elapsed, "s")
        metric(name, "loss", row.loss)
        metric(name, "iterations", row.iteration)
        metric(name, "final", last(data).loss)
        metric(name, "steps", last(data).iteration)
        if name == "fast"
            keep = data.iteration .<= 300
            outputs["window"] = (; iteration=data.iteration[keep], elapsed=data.elapsed[keep],
                                  loss=data.loss[keep])
        end
        return row
    end
    base = training("base")
    fast = training("fast")
    @test 9 < base.elapsed / fast.elapsed < 12
    @test abs(base.loss - fast.loss) < 0.001
    metric("fast", "speed", base.elapsed / fast.elapsed, "×")
    return record, outputs
end

function regenerate(root=RUNS)
    local record, outputs
    @testset "Saved runs" begin
        record, outputs = score_runs(root)
    end
    for (name, table) in outputs
        CSV.write(joinpath(root, "$name.csv"), table)
    end
    write(joinpath(root, "run_record.json"), JSON.json(record; pretty=2) * "\n")
end

abspath(PROGRAM_FILE) == (@__FILE__) && regenerate()

end
