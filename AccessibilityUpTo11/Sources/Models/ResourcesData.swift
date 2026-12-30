struct ResourcesData {
    let sections: [ResourceSectionData]
}

struct ResourceSectionData {
    let title: String
    var subsections: [ResourceSubsectionData] = []

    mutating func append(_ item: ResourceItem) {
        // Direct bullets under a platform share the original default subsection.
        if subsections.isEmpty {
            subsections.append(ResourceSubsectionData(title: "Resources"))
        }
        subsections[subsections.count - 1].items.append(item)
    }
}

struct ResourceSubsectionData {
    let title: String
    var items: [ResourceItem] = []
}

struct ResourceItem {
    let imagePath: String?
    let title: String
    let url: String
    let credit: String
    let detail: String
}
