import Foundation
import Testing
@testable import VauldyMCPSetup
import VauldyMCPRuntime

@Suite("Native setup routing remembers identity, never grants")
struct SetupSimpleFlowTests {
    @Test func customNamesAreRememberedByIDAndSameNamesDoNotImplyTheSameRoute() throws {
        try fixture { root in
            var intended = MCPAccessProfile(vaultPath: root.appendingPathComponent("vault/documents.json").path)
            intended.connectionKind = .oauth; intended.connectionName = "Mein Dokumentenhelfer"
            var foreign = intended; foreign.connectionID = UUID()
            foreign.connectionName = "ChatGPT"
            var preferences = SetupFlowPreferences(root: root)
            #expect(!preferences.isChatGPTRelay(profileID: intended.connectionID))
            try preferences.markChatGPTRelay(profileID: intended.connectionID)
            let reopened = SetupFlowPreferences(root: root)
            #expect(reopened.isChatGPTRelay(profileID: intended.connectionID))
            #expect(!reopened.isChatGPTRelay(profileID: foreign.connectionID))
            intended.connectionName = "ChatGPT"
            #expect(intended.connectionName == foreign.connectionName)
            #expect(reopened.isChatGPTRelay(profileID: intended.connectionID))
            #expect(!reopened.isChatGPTRelay(profileID: foreign.connectionID))
        }
    }

    @Test func markingMergesTheCurrentFileAndPersistsPrivateAtomicMetadataOnly() throws {
        try fixture { root in
            let a = UUID(), b = UUID()
            var first = SetupFlowPreferences(root: root)
            var second = SetupFlowPreferences(root: root)
            try first.markChatGPTRelay(profileID: a)
            try second.markChatGPTRelay(profileID: b)
            try second.markChatGPTRelay(profileID: b)
            let reopened = SetupFlowPreferences(root: root)
            #expect(reopened.chatGPTRelayProfileIDs == [a, b])
            #expect(!reopened.hasReadError)
            let file = root.appendingPathComponent("setup-flow.json")
            let permissions = try FileManager.default.attributesOfItem(atPath: file.path)[.posixPermissions] as? NSNumber
            #expect(permissions?.intValue == 0o600)
            let entries = try FileManager.default.contentsOfDirectory(atPath: root.path)
            #expect(!entries.contains { $0.hasPrefix(".setup-flow-") })
        }
    }

    @Test func damagedMetadataFailsClosedAndIsNotReplacedByMarking() throws {
        try fixture { root in
            let id = UUID(), file = root.appendingPathComponent("setup-flow.json")
            var cached = SetupFlowPreferences(root: root)
            try cached.markChatGPTRelay(profileID: id)
            let damaged = Data("{ damaged native metadata".utf8)
            try damaged.write(to: file)
            let reopened = SetupFlowPreferences(root: root)
            #expect(reopened.chatGPTRelayProfileIDs.isEmpty && reopened.hasReadError)
            #expect(!reopened.isChatGPTRelay(profileID: id))
            #expect(throws: SetupFlowPreferences.Failure.invalidFile) { try cached.markChatGPTRelay(profileID: UUID()) }
            #expect(cached.chatGPTRelayProfileIDs.isEmpty && cached.hasReadError)
            #expect(try Data(contentsOf: file) == damaged)
        }
    }

    @Test func futureVersionDuplicateIDsAndNonFilesDoNotCreateRoutingAuthority() throws {
        try fixture { root in
            let file = root.appendingPathComponent("setup-flow.json"), id = UUID()
            let values: [[String: Any]] = [
                ["version": 2, "chatGPTRelayProfileIDs": [id.uuidString]],
                ["version": 1, "chatGPTRelayProfileIDs": [id.uuidString, id.uuidString]],
                ["version": 1, "chatGPTRelayProfileIDs": ["not-a-uuid"]]
            ]
            for value in values {
                let bytes = try JSONSerialization.data(withJSONObject: value)
                try bytes.write(to: file)
                var preferences = SetupFlowPreferences(root: root)
                #expect(preferences.chatGPTRelayProfileIDs.isEmpty && preferences.hasReadError)
                #expect(throws: SetupFlowPreferences.Failure.invalidFile) { try preferences.markChatGPTRelay(profileID: UUID()) }
                #expect(try Data(contentsOf: file) == bytes)
            }
            try FileManager.default.removeItem(at: file)
            try FileManager.default.createDirectory(at: file, withIntermediateDirectories: false)
            #expect(SetupFlowPreferences(root: root).hasReadError)
        }
    }

    @Test func symlinkMetadataIsRejectedWithoutChangingTheTarget() throws {
        try fixture { root in
            let target = root.appendingPathComponent("unrelated.json")
            let bytes = Data("unrelated local bytes".utf8)
            try bytes.write(to: target)
            let link = root.appendingPathComponent("setup-flow.json")
            try FileManager.default.createSymbolicLink(at: link, withDestinationURL: target)
            var preferences = SetupFlowPreferences(root: root)
            #expect(preferences.chatGPTRelayProfileIDs.isEmpty && preferences.hasReadError)
            #expect(throws: SetupFlowPreferences.Failure.invalidFile) { try preferences.markChatGPTRelay(profileID: UUID()) }
            #expect(try Data(contentsOf: target) == bytes)
            #expect(try link.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink == true)
        }
    }

    @Test func missingMetadataHasNoWriteSideEffectsAndInvalidRootFailsClosed() throws {
        try fixture { root in
            let absent = root.appendingPathComponent("not-created")
            let preferences = SetupFlowPreferences(root: absent)
            #expect(preferences.chatGPTRelayProfileIDs.isEmpty && !preferences.hasReadError)
            #expect(!FileManager.default.fileExists(atPath: absent.path))
            let invalid = root.appendingPathComponent("ordinary-file")
            let bytes = Data("keep".utf8); try bytes.write(to: invalid)
            var bad = SetupFlowPreferences(root: invalid)
            #expect(bad.chatGPTRelayProfileIDs.isEmpty && bad.hasReadError)
            #expect(throws: SetupFlowPreferences.Failure.invalidFile) { try bad.markChatGPTRelay(profileID: UUID()) }
            #expect(try Data(contentsOf: invalid) == bytes)
        }
    }

    @Test func rememberingRouteNeverCreatesResumesOrExpandsAnAccessProfile() throws {
        try fixture { root in
            var profile = MCPAccessProfile(vaultPath: root.appendingPathComponent("vault/documents.json").path,
                allowedDocumentIDs: [UUID()], enabled: false, acknowledgedCloudDisclosure: true)
            profile.connectionKind = .oauth; profile.connectionName = "Individueller Name"
            let source = FileMCPProfileSource(url: root.appendingPathComponent("connections/\(profile.connectionID)/profile.json"))
            try source.save(profile)
            let before = try Data(contentsOf: source.url)
            let original = root.appendingPathComponent("original.pdf")
            let originalBytes = Data("synthetic original".utf8)
            try originalBytes.write(to: original)
            var preferences = SetupFlowPreferences(root: root)
            try preferences.markChatGPTRelay(profileID: profile.connectionID)
            #expect(try source.load() == profile)
            #expect(try Data(contentsOf: source.url) == before)
            #expect(try Data(contentsOf: original) == originalBytes)
            let connections = try FileManager.default.contentsOfDirectory(atPath: root.appendingPathComponent("connections").path)
            #expect(connections == [profile.connectionID.uuidString])
            #expect(MCPCompanionState(profile: profile, relay: .init(provisioned: true, paired: true,
                profileID: profile.connectionID, running: true)).phase == .paused)
        }
    }
}

private func fixture(_ body: (URL) throws -> Void) throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent("vauldy-setup-flow-test-\(UUID())")
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: root) }
    try body(root)
}
