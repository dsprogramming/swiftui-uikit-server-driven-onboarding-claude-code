struct FlowDTO: Decodable {
    let version: Int
    let steps: [StepDTO]
}
