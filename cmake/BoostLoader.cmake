set(BOOST_VERSION 1.90.0)

set(BOOST_COMPONENTS
        log
        container
        locale
        process
        property_tree
        uuid
        # Align needed by boost::json
        align
        json
        system
)
find_package(Boost ${BOOST_VERSION} COMPONENTS ${BOOST_COMPONENTS} QUIET)
if (NOT Boost_FOUND)
    message(STATUS "Boost (or some required components) not found, falling back to FetchContent instead")

    set(BOOST_INCLUDE_LIBRARIES ${BOOST_COMPONENTS})
    set(BOOST_ENABLE_CMAKE ON)
    FetchContent_Declare(
            Boost
            URL "https://github.com/boostorg/boost/releases/download/boost-${BOOST_VERSION}/boost-${BOOST_VERSION}-cmake.tar.xz"
            PATCH_COMMAND git apply ${PROJECT_SOURCE_DIR}/docker/patches/boost-log-getrandom.patch
    )
    FetchContent_MakeAvailable(Boost)

    set(Boost_FOUND TRUE)
    set(Boost_INCLUDE_DIRS "$<BUILD_INTERFACE:${Boost_SOURCE_DIR}/libs/headers/include>")
    if (NOT TARGET Boost::boost)
        add_library(Boost::boost INTERFACE IMPORTED GLOBAL)
        set_target_properties(Boost::boost PROPERTIES
                INTERFACE_INCLUDE_DIRECTORIES "${Boost_INCLUDE_DIRS}")
    endif ()
    set(Boost_LIBRARIES "")  # cmake-lint: disable=C0103
    foreach (component ${BOOST_COMPONENTS})
        list(APPEND Boost_LIBRARIES "Boost::${component}")
    endforeach ()
endif ()
include_directories(${Boost_INCLUDE_DIRS})