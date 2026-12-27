#if Generator
    import Path

    extension Generator {

        static func path(_ text: Swift.String) throws(Generator.Error) -> Path::Path {
            do throws(Path::Path.Error) {
                return try Path::Path(validating: text)
            } catch {
                throw .path(text)
            }
        }
    }
#endif
