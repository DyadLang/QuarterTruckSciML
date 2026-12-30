# Diagnostic refinement of an existing Adam checkpoint. Never publish this as
# lbfgs_weights.csv, which is reserved for the strict training workflow.
using QuarterTruckSciMLDemo
using DyadInterface
using CSV, DataFrames
include("result_checks.jl")

function refine(args)
    length(args) == 2 || error("Usage: refine.jl ADAM_CSV NEW_DIRECTORY")
    input, output = abspath.(args)
    weights = CSV.read(input, DataFrame)
    size(weights) == (1, 68) && all(x -> x isa Real && isfinite(x), first(weights)) ||
        error("Expected one row of 68 finite Adam weights")
    mkdir(output)
    path = joinpath(output, "lbfgs_candidate.csv")
    # The adapter maps optimizer_abstol to the absolute change in objective.
    fit = QuarterTruckSciMLDemo.TruckFullNNTrainingAnalysisLBFGS(;
        name=:lbfgs, initial_values_path=input, results_path=path,
        optimizer_abstol=1e-12, optimizer_maxiters=200)
    r = fit.r
    open(joinpath(output, "diagnostics.txt"), "w") do io
        report_optimizer(io, r)
    end
    report_optimizer(stdout, r)
    check_finite_fit(r)
    if r.retcode == DyadInterface.SciMLBase.ReturnCode.MaxIters
        r.original.stats.iterations == fit.spec.optimizer_maxiters ||
            error("L-BFGS stopped before completing the requested budget")
        @warn "Iteration limit reached. Candidate for validation only." path
    else
        check_lbfgs_optimality(r)
    end
    artifacts(fit, :ResultsExport)
end

refine(ARGS)
