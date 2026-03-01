// The Swift Programming Language
// https://docs.swift.org/swift-book

import ArgumentParser
import Foundation

@main
struct DevTools: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
		abstract: "Developer utilities.",
		subcommands: [LatestXcodeCommand.self]
	)
}

struct LatestXcodeCommand: AsyncParsableCommand {
	static let configuration = CommandConfiguration(
		commandName: "latest-xcode",
		abstract: "Print the latest Xcode version."
	)

	func run() async throws {
		let releases = try await fetchReleases()

		guard let latest = releases
			.sorted(by: { $0.dateOrder > $1.dateOrder })
			.first
		else {
			throw ValidationError("No release found.")
		}

		print("\(latest.name): \(latest.version.number)")
	}

	private func fetchReleases() async throws -> [XcodeRelease] {
		let url = URL(string: "https://xcodereleases.com/data.json")!
		let (data, response) = try await URLSession.shared.data(from: url)

		guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
			throw URLError(.badServerResponse)
		}
		return try JSONDecoder().decode([XcodeRelease].self, from: data)
	}
}

struct XcodeRelease: Decodable {
	let name: String
	let version: Version
	let dateOrder: Int

	struct Version: Decodable {
		let number: String
	}

	enum CodingKeys: String, CodingKey {
		case name
		case version
		case dateOrder = "_dateOrder"
	}
}
