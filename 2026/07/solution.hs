import Advent.Utils (runDay)
import Data.List.Extra (isInfixOf, replace, splitOn)
import Data.Map ((!), (!?))
import Data.Map qualified as Map
import Data.Maybe (catMaybes, fromJust, isJust, mapMaybe)

type Coord = (Int, Int)

type Place = String

data Direction = At Coord | From Coord Place | Between Place Place

type Input = [(Place, Direction)]

type Solution = String

parser :: String -> Input
parser = map parseDirection . lines
  where
    parseDirection line
      -- e.g. A is at 10606,13707
      | "at" `isInfixOf` direction =
          (place, At (read . (++ ")") . ('(' :) . drop 3 $ direction))
      -- e.g. B is +17,-161 from A
      | "from" `isInfixOf` direction =
          let [diff, fromPlace] = splitOn " from " direction
              diff' = read . (++ ")") . ('(' :) . replace "+" "" $ diff
           in (place, From diff' fromPlace)
      -- e.g. D is between E and B
      | "between" `isInfixOf` direction =
          let [x, y] = splitOn " and " $ drop 8 direction
           in (place, Between x y)
      | otherwise = error $ "unknown direction: " ++ line
      where
        [place, direction] = splitOn " is " line

sumCoords :: Coord -> Coord -> Coord
sumCoords (x1, y1) (x2, y2) = (x1 + x2, y1 + y2)

averageCoords :: Coord -> Coord -> Coord
averageCoords (x1, y1) (x2, y2) = ((x1 + x2) `div` 2, (y1 + y2) `div` 2)

computeDirection :: Input -> Place -> Maybe Coord
computeDirection directions place = case lookup place directions of
  Just (At coord) -> Just coord
  Just (From coord fromPlace) -> sumCoords coord <$> computeDirection directions fromPlace
  Just (Between placeX placeY) ->
    averageCoords <$> computeDirection directions placeX <*> computeDirection directions placeY
  Nothing -> Nothing

solve1 :: Input -> Solution
solve1 directions = show . fromJust $ computeDirection directions "SHOVEL"

type KnownDirections = Map.Map Place Coord

computeDirectionWithKnown :: Input -> KnownDirections -> Place -> Maybe Coord
computeDirectionWithKnown directions known place = firstJust $ map recurseDirection foundDirections
  where
    foundDirections = map snd . filter ((== place) . fst) $ directions
    recurseDirection (At coord) = Just coord
    recurseDirection (From coord fromPlace) = sumCoords coord <$> compute' fromPlace
    recurseDirection (Between placeX placeY) =
      averageCoords <$> compute' placeX <*> compute' placeY
    compute' place
      | isJust (known !? place) = known !? place
      | otherwise = computeDirectionWithKnown directions known place
    firstJust [] = Nothing
    firstJust (x : xs) = if isJust x then x else firstJust xs

computeDirections :: Input -> KnownDirections
computeDirections directions = go Map.empty
  where
    go :: KnownDirections -> KnownDirections
    go known
      | newKnown == known = newKnown
      | otherwise = go newKnown
      where
        base =
          Map.union known . Map.fromList $
            mapMaybe
              (\(place, _) -> (place,) <$> computeDirectionWithKnown directions known place)
              directions

        inferDirection known (place, At coords) = known
        inferDirection known (place, From (x, y) fromPlace) = newKnown
          where
            fromPlaceCoord = (\(placeX, placeY) -> (placeX - x, placeY - y)) <$> known !? place
            newKnown =
              if isJust fromPlaceCoord
                then Map.insert fromPlace (fromJust fromPlaceCoord) known
                else known
        inferDirection known (placeA, Between placeB placeC) = newKnown
          where
            placeBKnown =
              (\(placeAX, placeAY) (placeCX, placeCY) -> (placeB, (2 * placeAX - placeCX, 2 * placeAY - placeCY)))
                <$> known !? placeA
                <*> known !? placeC
            placeCKnown =
              (\(placeAX, placeAY) (placeBX, placeBY) -> (placeC, (2 * placeAX - placeBX, 2 * placeAY - placeBY)))
                <$> known !? placeA
                <*> known !? placeB
            inferences = Map.fromList . catMaybes $ [placeBKnown, placeCKnown]
            newKnown = Map.union known inferences
        newKnown = foldl inferDirection base directions

solve2 :: Input -> Solution
solve2 directions = show $ computeDirections directions ! "X"

main :: IO ()
main = runDay parser solve1 solve2