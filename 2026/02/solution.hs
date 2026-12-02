import Advent.Utils (runDay)
import Data.Function (on)
import Data.List (elemIndex, sortBy)
import Data.Maybe (fromMaybe)

type Input = [Char]

type Solution = Int

parser :: String -> Input
parser = id

getIndexOf :: Char -> Int
getIndexOf char = fromMaybe (-1) $ char `elemIndex` "roygbv"

getDistances :: [Char] -> Char -> [Int]
getDistances [] _ = []
getDistances (nextMove : moves) current =
  posDiff : getDistances moves nextMove
  where
    diff = getIndexOf nextMove - getIndexOf current
    posDiff = if diff <= 0 then diff + 6 else diff

solve1 :: Input -> Solution
solve1 moves = sum $ getDistances moves 'r'

solve2 :: Input -> Solution
solve2 moves = sum $ getDistances sortedMoves 'r'
  where
    reverseOrder = "rvbgyo"
    sortedMoves = sortBy (compare `on` (`elemIndex` reverseOrder)) moves

main :: IO ()
main = runDay parser solve1 solve2