cmake_minimum_required(VERSION 3.20)
project(remixbridge LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(JNI REQUIRED)

add_library(remixbridge SHARED
    src/remixbridge.cpp
    src/water_normals.cpp
)

target_include_directories(remixbridge PRIVATE
    include
    ${JNI_INCLUDE_DIRS}
)

target_link_libraries(remixbridge PRIVATE
    opengl32
    user32
    gdi32
    dbghelp
)

set_target_properties(remixbridge PROPERTIES
    OUTPUT_NAME "remixbridge"
    PREFIX ""
)
