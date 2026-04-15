module NeuralNetwork (Layer, train, predict, buildNetwork) where

import Data.List (transpose)

-- inner product of two vectors
dotProduct :: [Double] -> [Double] -> Double
dotProduct ws xs = sum (zipWith (*) ws xs)

-- preperation before activation function
forwardLinear :: [Double] -> [Double] -> Double -> Double
forwardLinear ws xs b = dotProduct ws xs + b

sigmoid :: Double -> Double
sigmoid z = 1.0 / (1.0 + exp (-z))

-- forward pass of a neuron
forwardNeuron :: [Double] -> [Double] -> Double -> Double
forwardNeuron ws xs b = sigmoid (forwardLinear ws xs b)

-- forward pass of a layer
forwardLayer :: [[Double]] -> [Double] -> [Double] -> [Double]
forwardLayer wsMatrix bs xs = zipWith (\ws b -> forwardNeuron ws xs b) wsMatrix bs

-- (weights, biases)
type Layer = ([[Double]], [Double])

-- forward pass of a network
forwardNetwork :: [Layer] -> [Double] -> [Double]
forwardNetwork layers initialInput = foldl applyLayer initialInput layers
   where 
      applyLayer :: [Double] -> Layer -> [Double]
      applyLayer input (wsMatrix, bs) = forwardLayer wsMatrix bs input

-- loss function: mean squared error
halfSquaredErrors :: [Double] -> [Double] -> [Double]
halfSquaredErrors ys ts = zipWith (\y t -> 0.5 * (y - t) ** 2) ys ts

-- mean squared error
mse :: [Double] -> [Double] -> Double
mse ys ts = sum (halfSquaredErrors ys ts) / fromIntegral (length ys)

-- derivative of sigmoid function with respect to its output
sigmoidDerivative :: Double -> Double
sigmoidDerivative y = y * (1.0 - y)

-- deltas for output layer
outputLayerDeltas :: [Double] -> [Double] -> [Double]
outputLayerDeltas ys ts = zipWith (\y t -> (y - t) * sigmoidDerivative y) ys ts

layerGradients :: [Double] -> [Double] -> ([[Double]], [Double])
layerGradients deltas inputs = (weightGrads, biasGrads)
   where
      biasGrads = deltas
      weightGrads = map (\delta -> map (* delta) inputs) deltas

hiddenLayerDeltas :: [[Double]] -> [Double] -> [Double] -> [Double]
hiddenLayerDeltas nextLayerMatrix nextLayerDeltas currentLayerYs =
   let 
      transposeWs = transpose nextLayerMatrix
      propagatedErrors = map (dotProduct nextLayerDeltas) transposeWs
      derevatives = map sigmoidDerivative currentLayerYs
   in zipWith (*) propagatedErrors derevatives

updateLayer :: Double -> Layer -> ([[Double]], [Double]) -> Layer
updateLayer eta (wsMatrix, bs) (wGrads, bGrads) = (newWsMatrix, newBs)
   where
      newBs = zipWith (\b grad -> b - eta * grad) bs bGrads
      newWsMatrix = zipWith (\ws wgs ->
         zipWith (\w wg -> w - eta * wg) ws wgs) wsMatrix wGrads

forwardPassAll :: [Layer] -> [Double] -> [[Double]]
forwardPassAll layers initialInput = scanl applyLayer initialInput layers
   where
      applyLayer :: [Double] -> Layer -> [Double]
      applyLayer input (wsMatrix, bs) = forwardLayer wsMatrix bs input

trainStep :: Double -> [Layer] -> [Double] -> [Double] -> [Layer]
trainStep eta layers input target = newLayers
   where
      activations = forwardPassAll layers input
      finalOutput = last activations
      outDelta = outputLayerDeltas finalOutput target
      wsMatrices = map fst layers
      nextWsAndCurrentYs = reverse (zip (tail wsMatrices) (init (tail activations)))
      hiddenDeltaRev = scanl (\nextDeltas (nextWs, currentYs) -> hiddenLayerDeltas nextWs nextDeltas currentYs) outDelta nextWsAndCurrentYs
      allDeltas = reverse hiddenDeltaRev
      layerGrads = zipWith layerGradients allDeltas (init activations)
      newLayers = zipWith (updateLayer eta) layers layerGrads

trainEpoch :: Double -> [Layer] -> [([Double], [Double])] -> [Layer]
trainEpoch eta network dataset = foldl (\net (inputs, targets) -> trainStep eta net inputs targets) network dataset

train :: Int -> Double -> [Layer] -> [([Double], [Double])] -> [Layer]
train 0 _ network _ = network
train epochs eta network dataset = train (epochs - 1) eta (trainEpoch eta network dataset) dataset

predict :: [Layer] -> [Double] -> [Double]
predict network input = last (forwardPassAll network input)

chunksOf :: Int -> [a] -> [[a]]
chunksOf _ [] = []
chunksOf n xs = take n xs : chunksOf n (drop n xs)

buildLayer :: Int -> Int -> [Double] -> (Layer, [Double])
buildLayer nIn nOut rnds =
   let
      weightCount = nIn * nOut
      biasCount = nOut
      (weightRnds, rnds') = splitAt weightCount rnds
      (biasRnds, rnds'') = splitAt biasCount rnds'
      wsMatrix = chunksOf nIn weightRnds
   in
      ((wsMatrix, biasRnds), rnds'')

buildNetwork :: [Int] -> [Double] -> [Layer]
buildNetwork sizes rnds = fst $ foldl step ([], rnds) layerPairs
   where
      layerPairs = zip sizes (tail sizes)
      step (layers, currentRnds) (nIn, nOut) =
         let (newLayer, nextRnds) = buildLayer nIn nOut currentRnds
         in (layers ++ [newLayer], nextRnds)
