import Foundation

@main
struct LEFactors {
    struct TimeoutError: Error {}

    static func main() async {
        let lower = UInt(pow(2.0, 18.0))
        let upper = UInt(pow(2.0, 36.0))

        while true {
            let n = UInt.random(in: lower...upper)

            do {
                let result = try await withThrowingTaskGroup(of: [UInt].self) { group in
                    group.addTask { return try await PrimeCache.shared.factors(of: n) }

                    group.addTask {
                        try await Task.sleep(for: .seconds(2))
                        throw TimeoutError()
                    }

                    defer { group.cancelAll() }

                    return try await group.next()!
                }

                if !result.isEmpty {
                    print(n, result)
                }

                try await Task.sleep(for: .seconds(1))
            } catch {
                print("\(n) error: \(error)")
            }
        }
    }
}

actor PrimeCache {
    static let shared = PrimeCache()

    private var lastChecked: UInt = 2
    private var orderedCache: [UInt] = [2]  // the ascendingness here is by happenstance

    func factors(of n: UInt) async throws -> [UInt] {
        guard n > 1, !orderedCache.contains(n) else { return [n] }

        var total = n
        var result: [UInt] = []
        var primeIndex = 0

        compositeness: while true {
            if primeIndex < orderedCache.count {
                let prime = orderedCache[primeIndex]

                multiplicity: while true {
                    let (quotient, remainder) = total.quotientAndRemainder(dividingBy: prime)
                    guard remainder == .zero else { break multiplicity }

                    result.append(prime)
                    total = quotient
                }

                primeIndex += 1

                if primeIndex.isMultiple(of: 1 << 8) {
                    try Task.checkCancellation()
                }
            } else {
                // All of cache has been tried; unless total is now prime, try for next cache element

                guard lastChecked < total else { break compositeness }

                let candidate = lastChecked + 1
                guard candidate <= total / candidate else { break compositeness }

                cacheOrSkip(candidate)
            }
        }

        if total > 1 {
            result.append(total)  // by now if total is still >1, it is prime
        }

        return Array(result.reversed())
    }

    private func cacheOrSkip(_ candidate: UInt) {
        var shouldSkip = false

        defer { lastChecked = candidate }

        for cached in orderedCache {
            guard (candidate / cached) > cached else { break }

            if candidate.isMultiple(of: cached) {
                shouldSkip = true
                break
            }
        }

        if !shouldSkip { orderedCache.append(candidate) }
    }
}
