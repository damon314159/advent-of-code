module Advent.Utils
  ( runDay,
    properFactors,
    splitAll,
    Grid,
    parseGrid,
    lookupGrid,
    lookupGridAxiswise,
    getGridHeight,
    getGridWidth,
  )
where

import Data.Map qualified as Map
import System.Environment (getArgs, getProgName)

-- | Generalises the program running for each day rather than duplicating between days
runDay :: (Show soln) => (String -> inp) -> (inp -> soln) -> (inp -> soln) -> IO ()
runDay parser solve1 solve2 = do
  part : rest <- getArgs
  progName <- getProgName
  let isTest = "-t" `elem` rest || "--test" `elem` rest
  let filepath = progName ++ if isTest then "/example.txt" else "/data.txt"
  let message = (if isTest then "example solution" else "solution") ++ " to part " ++ part ++ " is: "
  input <- parser <$> readFile filepath
  putStrLn message
  if read @Int part == 1
    then do
      print $ solve1 input
    else do
      print $ solve2 input

-- | Returns a list of all proper factors of n
properFactors :: Int -> [Int]
properFactors num = go num [1 .. num `div` 2]
  where
    go _ [] = []
    go n (divisor : divisors) =
      if n `mod` divisor == 0
        then divisor : go n divisors
        else go n divisors

-- | Generalises Prelude.splitAt to split a string into many sections of length n
splitAll :: Int -> String -> [String]
splitAll _ "" = []
splitAll n s = let (w, s') = splitAt n s in w : splitAll n s'

-- | Grid parsing
type Grid a = Map.Map (Int, Int) a

parseGrid :: (Char -> a) -> String -> Grid a
parseGrid parseChar = Map.fromList . concatMap parseLine . zip [0 ..] . lines
  where
    parseLine (row, line) = zipWith zipper [0 ..] (map (row,) line)
    zipper col (row, char) = ((row, col), parseChar char)

lookupGrid :: (Int, Int) -> Grid a -> Maybe a
lookupGrid = Map.lookup

lookupGridAxiswise :: Int -> Int -> Grid a -> Maybe a
lookupGridAxiswise row col = Map.lookup (row, col)

getGridWidth :: Grid a -> Int
getGridWidth = snd . fst . Map.findMax

getGridHeight :: Grid a -> Int
getGridHeight = fst . fst . Map.findMax