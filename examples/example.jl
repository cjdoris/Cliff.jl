#!/usr/bin/env julia
using Cliff

subtools = Parser([
    Argument("--tool"; choices = ["hammer", "saw", "wrench"], default = "hammer",
             help = "Select which helper tool to inspect or configure. (Default: hammer; Choices: hammer, saw, wrench)"),
    Argument("--list"; flag = true,
             help = "List available helper tools instead of targeting one.")
], [
    Command("set", [
        Argument("key"; help = "Configuration field to update for the selected tool."),
        Argument("value"; help = "New value to store under the configuration field.")
    ]; help = "Update a configuration entry for the selected helper tool.")
]; help = "Manage helper tools and their settings.")

tools_command = Command("tools", subtools.arguments, subtools.commands;
                        auto_help = false,
                        help = "Display or edit helper tool settings.")

parser = Parser([
    Argument("target"; help = "Primary target identifier for the run."),
    Argument(["--count", "-c"]; default = "1",
             help = "Number of times to execute the selected target. (Default: 1)"),
    Argument("--tag"; repeat = true,
             help = "Tag this invocation for filtering or reporting. (Repeatable)"),
    Argument("--help"; auto_help = true,
             help = "Show usage information for the active command."),
    Argument("--verbose"; flag = true,
             help = "Emit verbose logging during execution."),
    Argument("--profile"; choices = ["debug", "release"], default = "debug",
             help = "Build profile used for this run. (Default: debug; Choices: debug, release)"),
    Argument("--label"; regex = r"^[a-z0-9_-]+$", default = String[],
             help = "Apply labels that describe this invocation. (Repeatable)")
], [
    Command("run", [
        Argument("mode"; help = "Which run mode to execute."),
        Argument(["--threads", "-t"]; default = "4",
                 help = "Number of worker threads to allocate. (Default: 4)"),
        Argument("--repeat"; repeat = 1:3, choices = ["once", "twice", "thrice"],
                 help = "Repeat this operation a limited number of times. (Repeatable: 1-3; Choices: once, twice, thrice)"),
        Argument("--dry-run"; flag = true,
                 help = "Print the planned actions without running them.")
    ], [
        Command("fast", [
            Argument("--limit"; default = "10",
                     help = "Limit the amount of work the fast mode performs. (Default: 10)"),
            Argument("--extra"; repeat = true,
                     help = "Pass extra parameters into the fast runner. (Repeatable)")
        ]; help = "Run the fast-mode path with tuned limits."),
        Command("slow", [
            Argument("--interval"; default = "5",
                     help = "Interval between iterations of the slow mode. (Default: 5)")
        ]; help = "Run the slow-mode path with a fixed interval.")
    ]; help = "Execute the target task with the chosen options."),
    tools_command
]; help = "Top-level CLI for running targets and managing helper tools.")

args = parser()

# by default parsing exits julia on failure or on --help
@assert args.success
@assert !args["--help", Bool]

@show args.command

@show args["target", -]
@show args["--count", Int]
@show args["--tag", Vector{String}]
@show args["--verbose", Bool]
@show args["--profile"]
@show args["--label", Vector{String}]

if args.command[1] == "run"
    @show args["mode", 1]
    @show args["--threads", 1, Int]
    @show args["--repeat", 1, +]
    @show args["--dry-run", 1, Bool]
    if args.command[2] == "fast"
        @show args["--limit", 2, Int]
        @show args["--extra", 2, +]
    elseif args.command[2] == "slow"
        @show args["--interval", 2, Int]
    end
elseif args.command[1] == "tools"
    @show args["--tool", 1]
    @show args["--list", 1, Bool]
    if args.command[2] == "set"
        @show args["key", 2]
        @show args["value", 2]
    end
end
