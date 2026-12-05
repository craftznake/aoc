import std/strutils
import std/tables
import std/os

var inputPath = "input.txt"
if paramCount() >= 1:
    inputPath = paramStr(1)
let program = 
    try:
        readFile(inputPath).strip()
    except IOError as exc: 
        echo exc.msg
        system.quit(QuitFailure)
    
const
    Pattern = { 'r': 1, 'o': 2, 'y': 3, 'g': 4, 'b': 5, 'v': 6 }.toTable
    Lookup = { 1: 'r', 2: 'o', 3: 'y', 4: 'g', 5: 'b', 6: 'v' }.toTable

# Part 1
proc executeProgramPart1(program: string): int = 
    var
        idx = 1
        distance = 0
        started = false
    for pc in program:
        if not started:
            started = true
            if Pattern[pc] == idx:
                continue
        var nextIdx = Pattern[pc]
        if nextIdx <= idx:
            distance += nextIdx + 6 - idx
        else:
            distance += nextIdx - idx
        idx = nextIdx
    distance

# Part 2
proc executeProgramPart2(program: string): int = 
    var instructions = toCountTable(program)
    var distance = 0
    var pc = 'r'
    while true:
        if pc in instructions:
            distance += 6 * instructions[pc]
            instructions.del(pc)
        if instructions.len == 0:
            break

        var offset = 1
        while offset < 6:
            var nextIdx = Pattern[pc] - offset
            if nextIdx < 1:
                nextIdx += 6
            let maybeNextPc = Lookup[nextIdx]
            if maybeNextPc int instructions:
                pc = maybeNextPc
                distance +=  6 - offset
                instructions.inc(pc, -1)
                break
            inc offset
    distance

echo "part1: ", executeProgramPart1(program)
echo "part2: ", executeProgramPart2(program)
