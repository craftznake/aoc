use "files"
use "collections"

primitive InstructionsCount
    // Dead doing this 💀
    fun apply(pattern: String): (USize | None) =>
        let n = pattern.size()
        var i: USize = 0
        var d: USize = 1
        while d <= n do
          var offset: USize = 0

          while offset < d do
            let unit = Array[U8](d)
            var k: USize = 0
            while k < d do
              unit.push(0)
              k = k + 1
            end

            var valid = true
            i = 0

            while (i < n) and valid do
              let c = try pattern(i)? else 0 end

              if c != '?' then
                let j = (offset + i) % d
                let consistent = try
                  let old = unit(j)?
                  if old == 0 then
                    unit.update(j, c)?
                    true
                  else
                    old == c
                  end
                else
                  false
                end

                if not consistent then
                  valid = false
                end
              end

              i = i + 1
            end

            if valid then
              return d
            end

            offset = offset + 1
          end

          d = d + 1
        end

        None

actor Main
    new create(env: Env) =>
        // get the file name
        let file_path = try 
            env.args(1)?
        else
            env.exitcode(1)
            return
        end

        env.out.print("opening " + file_path)

        let caps = recover val FileCaps .> set(FileRead) .> set(FileStat) end
        let path = FilePath(FileAuth(env.root), file_path, caps) 
        match OpenFile(path)
        | let file: File => 
            var part1_result: USize =  0
            var content: String = ""
            for line in file.lines() do
                content = content.add(line.string())

                match InstructionsCount.apply(consume line)
                | let n: USize => part1_result = part1_result + n
                else
                    env.out.print("not found")
                end
            end
            env.out.print("Part 1: " + part1_result.string())
            match InstructionsCount.apply(consume content)
            | let result: USize => env.out.print("Part 2: " + result.string())
            else
                env.out.print("Part 2: not found")
            end

        | let err: FileErrNo =>
          let message = match err
          | FileError => "not found"
          else
            "dont know"
          end
          env.out.print("Couldn't open " + file_path + " " +  message)
          env.exitcode(1)
        end

