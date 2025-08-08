import gleam/dict.{type Dict}
import gleam/list
import gleam/result
import gleam/string

pub fn pt_1(input: String) -> Int {
  let start_loc = Location(x: 0, y: 0)
  do_pt_1(
    string.to_graphemes(input),
    start_loc,
    dict.from_list([#(start_loc, 1)]),
  )
}

pub fn pt_2(input: String) {
  let tracker =
    Tracker(
      s_loc: Location(x: 0, y: 0),
      r_loc: Location(x: 0, y: 0),
      steps: string.to_graphemes(input),
      visited: dict.from_list([#(Location(x: 0, y: 0), 2)]),
    )
  do_pt_2(tracker)
}

fn do_pt_2(tracker: Tracker) -> Int {
  // parse two moves, apply first to s, and second to r and recurse
  let moves = list.take(tracker.steps, 2)
  case moves {
    [s_direction, r_direction] -> {
      // set new locations for s and r
      let s_new_loc = parse_new_location(s_direction, tracker.s_loc)
      let r_new_loc = parse_new_location(r_direction, tracker.r_loc)
      // check new locations in visited
      case
        dict.get(tracker.visited, s_new_loc),
        dict.get(tracker.visited, r_new_loc)
      {
        Ok(s_visits), Ok(r_visits) -> {
          // update visited
          // update tracker and recurse
          do_pt_2(
            Tracker(
              s_loc: s_new_loc,
              r_loc: r_new_loc,
              steps: list.drop(tracker.steps, 2),
              visited: {
                dict.insert(tracker.visited, s_new_loc, s_visits + 1)
                |> dict.insert(r_new_loc, r_visits + 1)
              },
            ),
          )
        }
        Ok(s_visits), Error(_) -> {
          do_pt_2(
            Tracker(
              s_loc: s_new_loc,
              r_loc: r_new_loc,
              steps: list.drop(tracker.steps, 2),
              visited: {
                dict.insert(tracker.visited, s_new_loc, s_visits + 1)
                |> dict.insert(r_new_loc, 1)
              },
            ),
          )
        }
        Error(_), Ok(r_visits) -> {
          do_pt_2(
            Tracker(
              s_loc: s_new_loc,
              r_loc: r_new_loc,
              steps: list.drop(tracker.steps, 2),
              visited: {
                dict.insert(tracker.visited, s_new_loc, 1)
                |> dict.insert(r_new_loc, r_visits + 1)
              },
            ),
          )
        }
        _, _ -> {
          do_pt_2(
            Tracker(
              s_loc: s_new_loc,
              r_loc: r_new_loc,
              steps: list.drop(tracker.steps, 2),
              visited: {
                dict.insert(tracker.visited, s_new_loc, 1)
                |> dict.insert(r_new_loc, 1)
              },
            ),
          )
        }
      }
    }
    _ -> dict.size(tracker.visited)
  }
}

fn parse_new_location(direction: String, old_loc: Location) -> Location {
  case direction {
    "^" -> Location(..old_loc, y: old_loc.y + 1)
    ">" -> Location(..old_loc, x: old_loc.x + 1)
    "v" -> Location(..old_loc, y: old_loc.y - 1)
    _ -> Location(..old_loc, x: old_loc.x - 1)
  }
}

fn do_pt_1(
  moves: List(String),
  step: Location,
  tracker: Dict(Location, Int),
) -> Int {
  case list.first(moves) |> result.unwrap("") {
    "^" -> move("n", step, tracker, moves)
    ">" -> move("e", step, tracker, moves)
    "v" -> move("s", step, tracker, moves)
    "<" -> move("w", step, tracker, moves)
    _ -> dict.size(tracker)
  }
}

fn move(
  direction: String,
  step: Location,
  tracker: Dict(Location, Int),
  moves: List(String),
) {
  let new_step = parse_step(direction, step)
  case dict.get(tracker, step) {
    Ok(visits) -> {
      do_pt_1(
        list.drop(moves, 1),
        new_step,
        dict.insert(tracker, new_step, visits + 1),
      )
    }
    Error(_) -> {
      do_pt_1(list.drop(moves, 1), new_step, dict.insert(tracker, new_step, 1))
    }
  }
}

fn parse_step(direction: String, step: Location) -> Location {
  case direction {
    "n" -> Location(..step, y: step.y + 1)
    "s" -> Location(..step, y: step.y - 1)
    "e" -> Location(..step, x: step.x + 1)
    _ -> Location(..step, x: step.x - 1)
  }
}

type Location {
  Location(x: Int, y: Int)
}

type Tracker {
  Tracker(
    s_loc: Location,
    r_loc: Location,
    steps: List(String),
    visited: Dict(Location, Int),
  )
}
