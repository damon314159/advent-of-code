import Advent.Utils (Grid, getGridHeight, getGridWidth, lookupGrid, parseGrid, runDay)
import Data.Map qualified as Map

data Land = Tree | Ground deriving (Show, Eq, Ord)

parseLand :: Char -> Land
parseLand '#' = Tree
parseLand '.' = Ground

type Input = Grid Land

type Solution = Int

parser :: String -> Input
parser = parseGrid parseLand

solve1 :: Input -> Solution
solve1 grid = sum . map snd . Map.toList . Map.mapWithKey scanCell $ grid
  where
    scanCell :: (Int, Int) -> Land -> Int
    scanCell _ Ground = 0
    scanCell (row, col) Tree =
      sum
        . map
          ( \size ->
              if all
                ((== Just Tree) . (`lookupGrid` grid))
                [(row, col + size), (row + size, col), (row + size, col + size)]
                then 1
                else 0
          )
        $ [1 .. width]
    width = getGridWidth grid

solve2 :: Input -> Solution
solve2 grid = sum . map snd . Map.toList . Map.mapWithKey scanCell $ grid
  where
    scanCell :: (Int, Int) -> Land -> Int
    scanCell _ Ground = 0
    scanCell (row, col) Tree =
      sum
        . map
          ( \(rowOffset, colOffset) ->
              if all
                ((== Just Tree) . (`lookupGrid` grid))
                [(row + rowOffset, col + colOffset), (row + colOffset, col - rowOffset), (row + rowOffset + colOffset, col + colOffset - rowOffset)]
                then 1
                else 0
          )
        $ [(rowOffset, colOffset) | rowOffset <- [1 .. height], colOffset <- [0 .. width]]
    width = getGridWidth grid
    height = getGridHeight grid

main :: IO ()
main = runDay parser solve1 solve2