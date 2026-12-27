#if Generator
    import Byte
    import File_System
    import Path
    import W3C_XML

    extension Generator {

        static func run(_ arguments: [Swift.String]) throws(Generator.Error) {
            guard arguments.count == 4 else { throw .usage }
            let release = try Generator.Release(arguments[2])
            let source = try path(arguments[1])
            let bytes: [Byte]
            do throws(File::File.System.Read.Full.Error) {
                bytes = try File::File.System.Read.Full.bytes(at: source)
            } catch {
                throw .read(arguments[1])
            }
            let document: W3C.XML.Document
            do throws(W3C.XML.Parse.Error) {
                document = try W3C.XML.Document([Swift.UInt8](bitPatterns: bytes))
            } catch {
                throw .xml(error)
            }
            var territories: [Generator.Territory] = []
            for element in document.root.descendants("territory") {
                territories.append(try Generator.Territory(element))
            }
            for file in Generator(release: release, territories: territories).files {
                let name = arguments[3] + "/" + file.name
                let target = try path(name)
                let text = [Byte](utf8: file.text)
                do throws(File::File.System.Write.Atomic.Error) {
                    try File::File.System.Write.Atomic.write(text.span, to: target)
                } catch {
                    throw .write(name)
                }
            }
        }
    }
#endif
