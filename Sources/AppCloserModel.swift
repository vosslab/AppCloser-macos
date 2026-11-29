import AppKit
import Combine
import Foundation

struct RunningApp: Identifiable {
	let application: NSRunningApplication
	let name: String
	let icon: NSImage?
	var isSelected: Bool

	var id: NSRunningApplication { application }

	var identityDetail: String {
		let location = application.bundleIdentifier ?? application.executableURL?.path
		let process = "PID \(application.processIdentifier)"
		return location.map { "\($0) (\(process))" } ?? process
	}

	init(application: NSRunningApplication, isSelected: Bool) {
		self.application = application
		self.name = application.localizedName ?? "Unnamed app"
		self.icon = application.icon
		self.isSelected = isSelected
	}
}

@MainActor
final class AppCloserModel: ObservableObject {
	@Published var apps: [RunningApp] = []
	@Published var showAccessoryApps = false
	@Published private(set) var statusText: String?
	@Published var showConfirmation = false

	var onSuccessfulCompletion: () -> Void = {}
	var isClosing: Bool { statusText != nil }

	var selectedCount: Int {
		apps.filter(\.isSelected).count
	}

	var confirmationCount: Int {
		applicationsToClose.count
	}

	private let applicationProvider: () -> [NSRunningApplication]
	private let terminationRequest: (NSRunningApplication) -> Bool
	private var selectionByApplication: [NSRunningApplication: Bool] = [:]
	private var pendingApplications: Set<NSRunningApplication> = []
	private var failedApplications: Set<NSRunningApplication> = []
	private var terminationObservers: [NSRunningApplication: NSKeyValueObservation] = [:]
	private var applicationsToClose: [NSRunningApplication] = []

	init(
		applicationProvider: @escaping () -> [NSRunningApplication] = {
			NSWorkspace.shared.runningApplications
		},
		terminationRequest: @escaping (NSRunningApplication) -> Bool = {
			$0.terminate()
		}
	) {
		self.applicationProvider = applicationProvider
		self.terminationRequest = terminationRequest
	}

	func refresh() {
		guard !isClosing else { return }
		for app in apps {
			selectionByApplication[app.application] = app.isSelected
		}
		let runningApplications = applicationProvider().filter { !$0.isTerminated }
		let runningIDs = Set(runningApplications)
		selectionByApplication = selectionByApplication.filter { runningIDs.contains($0.key) }
		let currentApplication = NSRunningApplication.current
		apps = runningApplications
			.filter { application in
				(application.activationPolicy == .regular
					|| (showAccessoryApps && application.activationPolicy == .accessory))
					&& !application.isEqual(currentApplication)
					&& application.bundleIdentifier != "com.apple.finder"
					&& application.localizedName != nil
			}
			.map { application in
				RunningApp(
					application: application,
					isSelected: selectionByApplication[application]
						?? (application.activationPolicy == .regular)
				)
			}
			.sorted {
				$0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
			}
	}

	func selectAll() {
		setSelection(true)
	}

	func deselectAll() {
		setSelection(false)
	}

	func requestClosing() {
		guard !isClosing else { return }
		applicationsToClose = apps.filter(\.isSelected).map(\.application)
		showConfirmation = !applicationsToClose.isEmpty
	}

	func cancelClosing() {
		showConfirmation = false
		applicationsToClose = []
	}

	func confirmClosing() {
		guard !isClosing else { return }
		let selectedApplications = applicationsToClose
		guard !selectedApplications.isEmpty else { return }
		cancelClosing()
		statusText = "Sending quit requests."
		pendingApplications = Set(selectedApplications)

		for application in selectedApplications {
			if application.isTerminated {
				removeExitedApplication(application)
				continue
			}
			observeTermination(of: application)
			if !terminationRequest(application) && !application.isTerminated {
				failedApplications.insert(application)
			}
		}
		updateClosingStatus()
	}

	func returnToList() {
		terminationObservers = [:]
		pendingApplications = []
		failedApplications = []
		statusText = nil
		refresh()
	}

	private func setSelection(_ isSelected: Bool) {
		guard !isClosing else { return }
		for index in apps.indices {
			apps[index].isSelected = isSelected
		}
	}

	private func observeTermination(of application: NSRunningApplication) {
		terminationObservers[application] = application.observe(
			\.isTerminated,
			options: [.initial, .new]
		) { [weak self] application, _ in
			guard application.isTerminated else { return }
			Task { @MainActor [weak self] in
				guard let self, pendingApplications.contains(application) else { return }
				removeExitedApplication(application)
				updateClosingStatus()
			}
		}
	}

	private func removeExitedApplication(_ application: NSRunningApplication) {
		pendingApplications.remove(application)
		failedApplications.remove(application)
		terminationObservers[application] = nil
		apps.removeAll { $0.application.isEqual(application) }
	}

	private func updateClosingStatus() {
		if pendingApplications.isEmpty {
			statusText = nil
			onSuccessfulCompletion()
			return
		}

		let waitingNames = names(pendingApplications.subtracting(failedApplications))
		let failedNames = names(failedApplications)
		var messages: [String] = []
		if !waitingNames.isEmpty {
			messages.append("Waiting for \(waitingNames) to quit.")
		}
		if !failedNames.isEmpty {
			messages.append("Couldn't send a quit request to \(failedNames).")
		}
		statusText = messages.joined(separator: " ")
	}

	private func names(_ applications: Set<NSRunningApplication>) -> String {
		applications.map { $0.localizedName ?? "Unnamed app" }
			.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
			.joined(separator: ", ")
	}
}
