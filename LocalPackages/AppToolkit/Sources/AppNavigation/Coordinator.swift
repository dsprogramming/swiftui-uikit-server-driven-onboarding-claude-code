@MainActor
public protocol Coordinator: AnyObject {
    func start()

    /// Releases the work `start()` began, so an owner can replace or discard a coordinator without leaking in-flight work.
    func stop()
}
