import Advent.Utils (runDay)
import Data.List.Extra (find, splitOn)
import Data.Map ((!))
import Data.Map qualified as Map
import Data.Maybe (fromJust, isNothing, listToMaybe)
import Data.Set qualified as Set
import Debug.Trace (traceShow)

data Connection = Connect Int [Int]

type Input = [Connection]

type Solution = Int

parser :: String -> Input
parser = map parseLine . lines
  where
    parseLine line =
      let [from, tos] = splitOn "-" line
       in Connect (read from) (map read $ splitOn "," tos)

type Adjacency = Map.Map Int (Set.Set Int)

adjacencyList :: Input -> Adjacency
adjacencyList connections = go connections Map.empty
  where
    go [] adjacency = adjacency
    go ((Connect from tos) : connections) adjacency =
      let withForward = Map.insertWith Set.union from (Set.fromList tos) adjacency
          addBackwardTo = Map.upsert (maybe (Set.singleton from) (Set.insert from))
          withBackward = foldr addBackwardTo withForward tos
       in go connections withBackward

trimNode :: Int -> Adjacency -> Adjacency
trimNode node = Map.map (Set.delete node) . Map.delete node

solve1 :: Input -> Solution
solve1 connections = go $ adjacencyList connections
  where
    findLooseNodes = map fst . Map.toList . Map.filter ((< 4) . Set.size)
    trimLooseNodes adjacency = foldr trimNode adjacency $ findLooseNodes adjacency
    go adjacency
      | trimmed == adjacency = error "Trim got stuck, something is wrong"
      | Map.size trimmed == 1 = fst . head . Map.toList $ trimmed
      | otherwise = go trimmed
      where
        trimmed = trimLooseNodes adjacency

type Coords = Map.Map Int (Int, Int)

commonNeighbours :: Adjacency -> Int -> Int -> Set.Set Int
commonNeighbours adjacency x y = Set.intersection (adjacency ! x) (adjacency ! y)

absMaxSigned :: Int -> Int -> Int
absMaxSigned x y = if abs x >= abs y then x else y

moveAwayFromOrigin :: Int -> Int
moveAwayFromOrigin x
  | x == 0 = 0
  | x < 0 = x - 1
  | x > 0 = x + 1

getAddableNode :: Adjacency -> Coords -> Maybe (Int, Set.Set Int)
getAddableNode adjacency coords =
  listToMaybe . Map.toList $
    Map.filterWithKey
      ( \node neighbours ->
          node `Map.notMember` coords
            && Set.size (Set.filter (`Map.member` coords) neighbours) == 2
      )
      adjacency

addAddableNode :: Adjacency -> Coords -> Maybe Coords
addAddableNode adjacency coords = newCoords
  where
    addableNode = getAddableNode adjacency coords
    newCoord =
      fmap
        ( \(node, neighbours) ->
            let [a, b] = Set.toList $ Set.filter (`Map.member` coords) neighbours
                [(a1, a2), (b1, b2)] = map (coords !) [a, b]
             in (node, (absMaxSigned a1 b1, absMaxSigned a2 b2))
        )
        addableNode
    newCoords = fmap (\(node, coord) -> Map.insert node coord coords) newCoord

addAllAddableNodes :: Adjacency -> Coords -> Coords
addAllAddableNodes adjacency coords
  | isNothing newCoords = coords
  | otherwise = addAllAddableNodes adjacency (fromJust newCoords)
  where
    newCoords = addAddableNode adjacency coords

extendAxes :: Adjacency -> Coords -> Coords
extendAxes adjacency coords = Map.union coords newAxisCoords
  where
    axisNodes = map fst . Map.toList . Map.filter (\(x, y) -> x == 0 || y == 0) $ coords
    newAxisNodes =
      Map.toList $
        Map.filterWithKey
          ( \node neighbours ->
              node `Map.notMember` coords
                && Set.size (Set.filter (`elem` axisNodes) neighbours) == 1
          )
          adjacency
    getAxisCoord (node, neighbours) =
      let [neighbour] = Set.toList (Set.filter (`elem` axisNodes) neighbours)
          (neighbourX, neighbourY) = coords ! neighbour
       in (node, (moveAwayFromOrigin neighbourX, moveAwayFromOrigin neighbourY))
    newAxisCoords = Map.fromList $ map getAxisCoord newAxisNodes

buildFullCoords :: Adjacency -> Coords -> Coords
buildFullCoords adjacency coords
  | extended == added = extended
  | otherwise = buildFullCoords adjacency extended
  where
    added = addAllAddableNodes adjacency coords
    extended = extendAxes adjacency added

solve2 :: Input -> Solution
solve2 connections = traceShow transformedCoords 0
  where
    adjacency = adjacencyList connections
    centre = solve1 connections
    oppositeAxes =
      let [a, b, c, d] = Set.toList $ adjacency ! centre
       in fromJust $
            find
              (\((a, b), (c, d)) -> Set.size (commonNeighbours adjacency a b) == 1)
              [((a, b), (c, d)), ((a, c), (b, d)), ((a, d), (b, c))]
    seedCoords =
      let ((a, b), (c, d)) = oppositeAxes
       in Map.fromList $ (centre, (0, 0)) : zip [a, b, c, d] [(0, 1), (0, -1), (1, 0), (-1, 0)]
    coords = buildFullCoords adjacency seedCoords
    interestingCoords = Map.filterKeys (`elem` [1, 2, 3, 2026]) coords
    -- i just printed out the interesting coords and determined this transform mentally lol
    transform (x, y) = (y + 40, -x + 46)
    transformedCoords = Map.map transform interestingCoords

main :: IO ()
main = runDay parser solve1 solve2