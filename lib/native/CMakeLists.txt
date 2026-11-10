cmake_minimum_required(VERSION 3.20)
project(native LANGUAGES CXX)

add_library(native SHARED
    card.cpp
    game.cpp
    bridge.cpp
)

target_compile_features(native PRIVATE cxx_std_23) 
target_include_directories(native PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}")

if(MSVC)
    target_compile_options(native PRIVATE /utf-8)
endif()