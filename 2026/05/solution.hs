import Advent.Utils (runDay)
import Data.List.Extra (nub, replace, sort, splitOn)
import Numeric (showOct)

data Instruction = Append Int | Mult Int | Div Int | Swap Int Int | Oct | Backspace

type Input = [Instruction]

type Solution = Int

parseInstruction :: String -> Instruction
parseInstruction ['[', x, ']'] = Append . read $ [x]
parseInstruction ['[', '*', x, ']'] = Mult . read $ [x]
parseInstruction ['[', '/', x, ']'] = Div . read $ [x]
parseInstruction ['[', x, '-', '>', y, ']'] = Swap (read [x]) (read [y])
parseInstruction "[oct]" = Oct
parseInstruction "[bksp]" = Backspace
parseInstruction other = error $ "unrecognised instruction: " ++ other

parser :: String -> Input
parser = map parseInstruction . splitOn " "

applyInstruction :: Instruction -> Int -> Int
applyInstruction (Append x) num = num * 10 + x
applyInstruction (Mult x) num = num * x
applyInstruction (Div x) num = num `div` x
applyInstruction (Swap x y) num = read $ replace (show x) (show y) (show num)
applyInstruction Oct num = read (showOct num "")
applyInstruction Backspace num =
  read $
    let str = init (show num)
     in if null str then "0" else str

allButtonSequencesOfLength :: [Instruction] -> Int -> [[Instruction]]
allButtonSequencesOfLength _ 0 = [[]]
allButtonSequencesOfLength instructions n =
  concatMap (\seq -> map (: seq) instructions) $ allButtonSequencesOfLength instructions (n - 1)

allButtonSequences :: [Instruction] -> [[Instruction]]
allButtonSequences instructions = concatMap (allButtonSequencesOfLength instructions) [0 .. 3]

solve1 :: Input -> Solution
solve1 instructions = sum . nub . sort $ results
  where
    applySequence = foldr applyInstruction 0
    results = map applySequence $ allButtonSequences instructions

solve2 :: Input -> Solution
solve2 instructions = go instructions [0]
  where
    -- given the current possible numbers,
    -- find the nums you can get by pressing every button from those nums
    -- keep doing this until the list stops changing
    apply instructions = concatMap (\num -> map (`applyInstruction` num) instructions)
    go instructions startingNums =
      let results = nub . sort . filter (<= 9999) $ apply instructions startingNums
       in if results == startingNums
            then sum results
            else go instructions results

main :: IO ()
main = runDay parser solve1 solve2