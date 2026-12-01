import Advent.Utils (runDay)
import Data.Function (on)
import Data.List (group, sort, sortBy)
import Data.Ord (compare)

type Line = Int

type Input = [Line]

type Solution = Int

parser :: String -> Input
parser = map read . lines

sortByFrequency :: [Line] -> [Line]
sortByFrequency = map head . sortBy (compare `on` length) . group . sort

solve1 :: Input -> Solution
solve1 = product . take 3 . reverse . sortByFrequency

solve2 :: Input -> Solution
solve2 = product . take 3 . sortByFrequency

main :: IO ()
main = runDay parser solve1 solve2