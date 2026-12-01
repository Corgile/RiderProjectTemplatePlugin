#pragma once

// NATIVELIB_STATIC  : consuming (or building) the static library
// NATIVELIB_EXPORTS : building the DLL
// default          : consuming the DLL
#if defined(NATIVELIB_STATIC)
#define NATIVELIB_API
#elif defined(NATIVELIB_EXPORTS)
#define NATIVELIB_API __declspec(dllexport)
#else
#define NATIVELIB_API __declspec(dllimport)
#endif
