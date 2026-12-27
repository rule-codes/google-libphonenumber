#if Generator
    extension Generator {

        struct Release {

            var major: Swift.Int

            var minor: Swift.Int

            var patch: Swift.Int
        }
    }

    extension Generator.Release {

        init(_ text: Swift.String) throws(Generator.Error) {
            let parts = text.split(separator: ".").compactMap { Swift.Int($0) }
            guard parts.count == 3 else { throw .release(text) }
            self.init(major: parts[0], minor: parts[1], patch: parts[2])
        }
    }
#endif
