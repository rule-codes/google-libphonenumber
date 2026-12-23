import W3C_XML

extension Generator {

    static func run(_ arguments: [Swift.String]) throws(Generator.Error) {
        guard arguments.count == 4 else { throw .usage }
        let release = arguments[2].split(separator: ".").compactMap { Swift.Int($0) }
        guard release.count == 3 else { throw .release(arguments[2]) }
        let bytes = try read(try path(arguments[1]))
        let document: W3C.XML.Document
        do throws(W3C.XML.Parse.Error) {
            document = try W3C.XML.Document(bytes)
        } catch {
            throw .xml(error)
        }
        var territories: [Generator.Territory] = []
        for element in document.root.descendants("territory") {
            territories.append(try Generator.Territory(element))
        }
        for file in Generator(release: release, territories: territories).files {
            try write(file.text, to: try path(arguments[3] + "/" + file.name))
        }
    }
}
