struct StepDTO: Decodable {
    let id: String
    let type: String
    let options: [String]?
}
