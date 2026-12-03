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

type ScanCell = (Int, Int) -> Land -> Int

-- Look at each cell of the grid one by one, count the squares that start there, then sum it all
countSquares :: ScanCell -> Grid Land -> Int
countSquares scanCell = sum . map snd . Map.toList . Map.mapWithKey scanCell

-- Take in the top left of a square, and the vector to its top right corner, return the other 3 coords
getOther3Corners :: (Int, Int) -> (Int, Int) -> [(Int, Int)]
getOther3Corners firstCorner nextVertexOffset =
  [ (row + rowOffset, col + colOffset),
    (row + colOffset, col - rowOffset),
    (row + rowOffset + colOffset, col + colOffset - rowOffset)
  ]
  where
    (row, col) = firstCorner
    (rowOffset, colOffset) = nextVertexOffset

countTrues :: [Bool] -> Int
countTrues = length . filter id

--
-- Both parts 1 and 2 follow the same pattern.
-- Define how to count all the squares that start at a particular cell
-- For part 1 all the squares are grid aligned with a max size equal to the width of the input
-- For part 2 all squares can have a side that is any vector from (0, 1) up to (height, width)
-- Generate a list containing all possible squares, then calc the coords for their corners
-- If those corners all exist and are all trees, then return True for that square
-- Then count up how many squares existed for that cell
-- Then do that across all cells in the grid, and add them up
--

solve1 :: Input -> Solution
solve1 grid = countSquares scanCell grid
  where
    width = getGridWidth grid
    scanCell _ Ground = 0
    scanCell coords Tree =
      countTrues
        . map
          ( \squareSize ->
              all
                ((== Just Tree) . (`lookupGrid` grid))
                $ getOther3Corners coords (0, squareSize)
          )
        $ [1 .. width]

solve2 :: Input -> Solution
solve2 grid = countSquares scanCell grid
  where
    width = getGridWidth grid
    height = getGridHeight grid
    scanCell _ Ground = 0
    scanCell coords Tree =
      countTrues
        . map
          ( \offset ->
              all
                ((== Just Tree) . (`lookupGrid` grid))
                $ getOther3Corners coords offset
          )
        $ [(rowOffset, colOffset) | rowOffset <- [0 .. height], colOffset <- [1 .. width]]

main :: IO ()
main = runDay parser solve1 solve2