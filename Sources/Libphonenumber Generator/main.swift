#if Generator
    #if canImport(Darwin)
        import Darwin
    #elseif canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #elseif canImport(Android)
        import Android
    #elseif canImport(ucrt)
        import ucrt
    #endif

    do throws(Generator.Error) {
        try Generator.run(CommandLine.arguments)
    } catch {
        print("Libphonenumber Generator: \(error)")
        exit(1)
    }
#endif
