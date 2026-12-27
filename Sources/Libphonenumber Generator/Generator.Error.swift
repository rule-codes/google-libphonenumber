#if Generator
    import W3C_XML

    extension Generator {

        enum Error: Swift.Error {

            case usage

            case path(Swift.String)

            case read(Swift.String)

            case write(Swift.String)

            case release(Swift.String)

            case xml(W3C.XML.Parse.Error)

            case missing(Swift.String, territory: Swift.String)

            case lengths(Swift.String)
        }
    }
#endif
