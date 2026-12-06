import argv
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/set
import gleam/string
import simplifile

@external(erlang, "erlange", "halt")
fn exit(code: int) -> a

fn part_1(map: List(List(String))) -> Int {
  let trees =
    list.index_fold(map, set.new(), fn(acc, row, r) {
      list.index_fold(row, acc, fn(row_acc, cell, c) {
        case cell {
          "#" -> set.insert(row_acc, #(r, c))
          _ -> row_acc
        }
      })
    })

  let rows = list.length(map)
  let cols =
    map
    |> list.first()
    |> result.map(list.length)
    |> result.unwrap(0)
  case rows >= 2 && cols >= 2 {
    False -> 0
    True -> {
      // Top-left corner (r1, c1)
      // int.range, to is exclusive
      int.range(from: 0, to: rows - 1, with: 0, run: fn(acc1, r1) {
        int.range(from: 0, to: cols - 1, with: acc1, run: fn(acc2, c1) {
          case set.contains(trees, #(r1, c1)) {
            False -> acc2
            True -> {
              let max_size = int.min(rows - 1 - r1, cols - 1 - c1)

              int.range(
                from: 1,
                to: max_size + 1,
                with: acc2,
                run: fn(acc3, size) {
                  let t2 = #(r1 + size, c1 + size)
                  let t3 = #(r1, c1 + size)
                  let t4 = #(r1 + size, c1)
                  case
                    set.contains(trees, t2)
                    && set.contains(trees, t3)
                    && set.contains(trees, t4)
                  {
                    True -> acc3 + 1
                    _ -> acc3
                  }
                },
              )
            }
          }
        })
      })
    }
  }
}

fn part_2(map: List(List(String))) -> Int {
  let trees =
    list.index_fold(map, set.new(), fn(acc, row, r) {
      list.index_fold(row, acc, fn(row_acc, cell, c) {
        case cell {
          "#" -> set.insert(row_acc, #(r, c))
          _ -> row_acc
        }
      })
    })
  let rows = list.length(map)
  let cols =
    map
    |> list.first()
    |> result.map(list.length)
    |> result.unwrap(0)

  int.range(from: 0, to: rows, with: 0, run: fn(acc1, r1) {
    int.range(from: 0, to: cols, with: acc1, run: fn(acc2, c1) {
      case set.contains(trees, #(r1, c1)) {
        False -> acc2
        True ->
          int.range(from: 1, to: rows - r1, with: acc2, run: fn(acc3, dr) {
            int.range(from: -c1, to: 1, with: acc3, run: fn(acc4, dc) {
              let t2 = #(r1 + dr, c1 + dc)
              let t3 = #(r1 + dr - dc, c1 + dc + dr)
              let t4 = #(r1 - dc, c1 + dr)
              case
                set.contains(trees, t2)
                && set.contains(trees, t3)
                && set.contains(trees, t4)
              {
                True -> acc4 + 1
                _ -> acc4
              }
            })
          })
      }
    })
  })
}

pub fn main() -> Nil {
  let file_path = case argv.load().arguments {
    [path] -> path
    _ -> {
      io.println("using default file path: input.txt")
      "input.txt"
    }
  }
  let content = case simplifile.read(from: file_path) {
    Ok(contents) -> contents
    Error(error) -> {
      io.println("Failed to read file: " <> simplifile.describe_error(error))
      exit(1)
    }
  }
  io.println(content)
  // this means, create the pipeline that 
  // 1. trim the string
  // 2. split into lines
  // 3. split each line into list of chars
  let map: List(List(String)) =
    content
    |> string.trim()
    |> string.split(on: "\n")
    |> list.map(string.to_graphemes)

  echo "Part 1:" <> int.to_string(part_1(map))
  echo "Part 2:" <> int.to_string(part_2(map))

  Nil
}
