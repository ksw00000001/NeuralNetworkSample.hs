module Main (main) where
import System.Random (newStdGen, randomRs)
import NeuralNetwork

xorData :: [([Double], [Double])]
xorData = [ ([0, 0], [0])
             , ([0, 1], [1])
             , ([1, 0], [1])
             , ([1, 1], [0]) ]

main :: IO ()
main = do
   gen <- newStdGen
   let infiniteRandoms = randomRs (-1, 1) gen :: [Double]
   let networkShape = [2, 2, 1]
   let initialNetwork = buildNetwork networkShape infiniteRandoms

   let eta = 0.5
   let epochs = 10000

   putStrLn $ "Network of shape " ++ show networkShape ++ " initialized with random weights and biases."
   putStrLn $ "Training for " ++ show epochs ++ " epochs with learning rate "
      ++ show eta ++ "."
   putStrLn "Training is starting..."

   let trainedNet =  train epochs eta initialNetwork xorData


   putStrLn "Training complete. Testing the network on XOR inputs:"
   putStrLn $ "Input: [0, 0], Expected Output: [0], Network Output: " ++ show (predict trainedNet [0, 0])
   putStrLn $ "Input: [0, 1], Expected Output: [1], Network Output: " ++ show (predict trainedNet [0, 1])
   putStrLn $ "Input: [1, 0], Expected Output: [1], Network Output: " ++ show (predict trainedNet [1, 0])
   putStrLn $ "Input: [1, 1], Expected Output: [0], Network Output: " ++ show (predict trainedNet [1, 1])
