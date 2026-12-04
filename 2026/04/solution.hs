import Advent.Utils (runDay)
import Data.List (find, findIndex, inits, intercalate)
import Data.Maybe (fromMaybe, isJust, isNothing)

type Line = String

type Input = [Line]

type Solution = Int

parser :: String -> Input
parser = lines

allSequencesOfLength :: Int -> [String]
allSequencesOfLength 0 = [""]
allSequencesOfLength n = concatMap (\seq -> map (: seq) "roygbv") $ allSequencesOfLength (n - 1)

allSequences :: [[String]]
allSequences = map allSequencesOfLength [0 ..]

sequenceMatchesLine :: String -> Line -> Bool
sequenceMatchesLine "" = const False
sequenceMatchesLine seq = sequenceMatchesLine' repeatingSeq
  where
    repeatingSeq = cycle seq
    sequenceMatchesLine' _ "" = True
    sequenceMatchesLine' (_ : seq') ('?' : line') = sequenceMatchesLine' seq' line'
    sequenceMatchesLine' (seqChar : seq') (lineChar : line') =
      (seqChar == lineChar) && sequenceMatchesLine' seq' line'

solve1 :: Input -> Solution
solve1 = sum . map lineCost
  where
    lineCost line = let (Just cost) = findIndex (any (`sequenceMatchesLine` line)) allSequences in cost

updateSeqAt :: String -> Int -> Char -> String
updateSeqAt seq pos newChar = take pos seq ++ (newChar : drop (pos + 1) seq)

sequenceMatchesLineWithUnknowns :: String -> Line -> Bool
sequenceMatchesLineWithUnknowns "" = const False
sequenceMatchesLineWithUnknowns seq = sequenceMatchesLine' seq
  where
    sequenceMatchesLine' seq line
      | isJust mismatch = False
      | isNothing nextForcedUnknown = True
      | otherwise = let (Just nextSeq') = nextSeq in sequenceMatchesLine' nextSeq' line
      where
        doCharsMismatch (seqChar, lineChar) = seqChar /= lineChar && seqChar /= '?' && lineChar /= '?'
        isUnknownInSeqKnowable (seqChar, lineChar) = seqChar == '?' && lineChar /= '?'
        sideBySide = zip (cycle seq) line
        mismatch = find doCharsMismatch sideBySide
        nextForcedUnknown = findIndex isUnknownInSeqKnowable sideBySide
        nextSeq = fmap (\index -> updateSeqAt seq (index `mod` length seq) (line !! index)) nextForcedUnknown

solve2 :: Input -> Solution
solve2 lines = lineCost $ intercalate "" lines
  where
    lineCost line = let (Just cost) = findIndex (`sequenceMatchesLineWithUnknowns` line) (inits line) in cost

main :: IO ()
main = runDay parser solve1 solve2