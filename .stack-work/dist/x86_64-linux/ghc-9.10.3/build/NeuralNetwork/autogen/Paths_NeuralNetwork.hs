{-# LANGUAGE CPP #-}
{-# LANGUAGE NoRebindableSyntax #-}
#if __GLASGOW_HASKELL__ >= 810
{-# OPTIONS_GHC -Wno-prepositive-qualified-module #-}
#endif
{-# OPTIONS_GHC -fno-warn-missing-import-lists #-}
{-# OPTIONS_GHC -w #-}
module Paths_NeuralNetwork (
    version,
    getBinDir, getLibDir, getDynLibDir, getDataDir, getLibexecDir,
    getDataFileName, getSysconfDir
  ) where


import qualified Control.Exception as Exception
import qualified Data.List as List
import Data.Version (Version(..))
import System.Environment (getEnv)
import Prelude


#if defined(VERSION_base)

#if MIN_VERSION_base(4,0,0)
catchIO :: IO a -> (Exception.IOException -> IO a) -> IO a
#else
catchIO :: IO a -> (Exception.Exception -> IO a) -> IO a
#endif

#else
catchIO :: IO a -> (Exception.IOException -> IO a) -> IO a
#endif
catchIO = Exception.catch

version :: Version
version = Version [0,1,0,0] []

getDataFileName :: FilePath -> IO FilePath
getDataFileName name = do
  dir <- getDataDir
  return (dir `joinFileName` name)

getBinDir, getLibDir, getDynLibDir, getDataDir, getLibexecDir, getSysconfDir :: IO FilePath




bindir, libdir, dynlibdir, datadir, libexecdir, sysconfdir :: FilePath
bindir     = "/home/ks/project/NN/NeuralNetwork/.stack-work/install/x86_64-linux/4fbe809f0e34fb5ac5408a3b2a762d77206a167e43e3d38b515672cbf5fb41e9/9.10.3/bin"
libdir     = "/home/ks/project/NN/NeuralNetwork/.stack-work/install/x86_64-linux/4fbe809f0e34fb5ac5408a3b2a762d77206a167e43e3d38b515672cbf5fb41e9/9.10.3/lib/x86_64-linux-ghc-9.10.3-b4c3/NeuralNetwork-0.1.0.0-K8g9F4TU7Mz9oA3Tylbf80-NeuralNetwork"
dynlibdir  = "/home/ks/project/NN/NeuralNetwork/.stack-work/install/x86_64-linux/4fbe809f0e34fb5ac5408a3b2a762d77206a167e43e3d38b515672cbf5fb41e9/9.10.3/lib/x86_64-linux-ghc-9.10.3-b4c3"
datadir    = "/home/ks/project/NN/NeuralNetwork/.stack-work/install/x86_64-linux/4fbe809f0e34fb5ac5408a3b2a762d77206a167e43e3d38b515672cbf5fb41e9/9.10.3/share/x86_64-linux-ghc-9.10.3-b4c3/NeuralNetwork-0.1.0.0"
libexecdir = "/home/ks/project/NN/NeuralNetwork/.stack-work/install/x86_64-linux/4fbe809f0e34fb5ac5408a3b2a762d77206a167e43e3d38b515672cbf5fb41e9/9.10.3/libexec/x86_64-linux-ghc-9.10.3-b4c3/NeuralNetwork-0.1.0.0"
sysconfdir = "/home/ks/project/NN/NeuralNetwork/.stack-work/install/x86_64-linux/4fbe809f0e34fb5ac5408a3b2a762d77206a167e43e3d38b515672cbf5fb41e9/9.10.3/etc"

getBinDir     = catchIO (getEnv "NeuralNetwork_bindir")     (\_ -> return bindir)
getLibDir     = catchIO (getEnv "NeuralNetwork_libdir")     (\_ -> return libdir)
getDynLibDir  = catchIO (getEnv "NeuralNetwork_dynlibdir")  (\_ -> return dynlibdir)
getDataDir    = catchIO (getEnv "NeuralNetwork_datadir")    (\_ -> return datadir)
getLibexecDir = catchIO (getEnv "NeuralNetwork_libexecdir") (\_ -> return libexecdir)
getSysconfDir = catchIO (getEnv "NeuralNetwork_sysconfdir") (\_ -> return sysconfdir)



joinFileName :: String -> String -> FilePath
joinFileName ""  fname = fname
joinFileName "." fname = fname
joinFileName dir ""    = dir
joinFileName dir fname
  | isPathSeparator (List.last dir) = dir ++ fname
  | otherwise                       = dir ++ pathSeparator : fname

pathSeparator :: Char
pathSeparator = '/'

isPathSeparator :: Char -> Bool
isPathSeparator c = c == '/'
