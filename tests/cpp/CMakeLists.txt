# Standalone build of the HomeSlotsModel test:
#   cmake -S tests/cpp -B /tmp/hs-build -DHOMESLOTS_SRC=/path/to/plasma-bigscreen/containments/homescreen/plugin
#   cmake --build /tmp/hs-build && ctest --test-dir /tmp/hs-build --output-on-failure
cmake_minimum_required(VERSION 3.16)
project(homeslotsmodel_test CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_AUTOMOC ON)
find_package(Qt6 REQUIRED COMPONENTS Core Test)
enable_testing()
add_executable(test_homeslotsmodel test_homeslotsmodel.cpp ${HOMESLOTS_SRC}/homeslotsmodel.cpp)
target_include_directories(test_homeslotsmodel PRIVATE ${HOMESLOTS_SRC})
target_link_libraries(test_homeslotsmodel Qt6::Core Qt6::Test)
add_test(NAME homeslotsmodel COMMAND test_homeslotsmodel)
