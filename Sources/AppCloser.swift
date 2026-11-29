import AppKit
import SwiftUI

@main
struct AppCloser: App {
	var body: some Scene {
		WindowGroup {
			AppCloserView()
		}
		.commands {
			CommandGroup(replacing: .newItem) { }
		}
	}
}

struct AppCloserView: View {
	@Environment(\.accessibilityReduceTransparency) private var reduceTransparency
	@Environment(\.colorSchemeContrast) private var colorSchemeContrast
	@StateObject private var model = AppCloserModel()

	var body: some View {
		appList
			.frame(minWidth: 480, idealWidth: 720, minHeight: 360, idealHeight: 600)
			.toolbar {
				ToolbarItemGroup(placement: .automatic) {
					Button("Refresh", systemImage: "arrow.clockwise") {
						model.refresh()
					}
					.disabled(model.isClosing)
					.accessibilityLabel("Refresh app list")

					Menu("Selection", systemImage: "checkmark.circle") {
						Button("Select All") {
							model.selectAll()
						}
						Button("Deselect All") {
							model.deselectAll()
						}
					}
					.disabled(model.isClosing || model.apps.isEmpty)
				}
			}
			.onAppear {
				model.onSuccessfulCompletion = {
					NSApplication.shared.terminate(nil)
				}
				model.refresh()
			}
			.alert(
				"Quit \(model.confirmationCount) app\(model.confirmationCount == 1 ? "" : "s")?",
				isPresented: $model.showConfirmation
			) {
				Button("Cancel", role: .cancel) {
					model.cancelClosing()
				}
				Button("Quit", role: .destructive) {
					model.confirmClosing()
				}
			} message: {
				Text("Each app receives its normal Quit command and may ask you to save work.")
			}
	}

	private var appList: some View {
		let duplicateNames = Set(Dictionary(grouping: model.apps, by: \.name)
			.filter { $0.value.count > 1 }.keys)
		return List {
			Section {
				Toggle("Include menu bar apps", isOn: $model.showAccessoryApps)
					.disabled(model.isClosing)
					.onChange(of: model.showAccessoryApps) { _ in
						model.refresh()
					}
			}

			Section("Running Apps") {
				ForEach($model.apps) { $app in
					appRow($app, showsDetail: duplicateNames.contains(app.name))
				}
			}
		}
		.listStyle(.inset)
		.modifier(BottomActionBar(
			usesOpaqueFallback: reduceTransparency || colorSchemeContrast == .increased
		) {
			actionBar
		})
	}

	private func appRow(_ app: Binding<RunningApp>, showsDetail: Bool) -> some View {
		Toggle(isOn: app.isSelected) {
			HStack(spacing: 10) {
				if let icon = app.wrappedValue.icon {
					Image(nsImage: icon)
						.resizable()
						.frame(width: 32, height: 32)
						.accessibilityHidden(true)
				}
				VStack(alignment: .leading, spacing: 1) {
					Text(app.wrappedValue.name)
						.lineLimit(1)
					if showsDetail {
						Text(app.wrappedValue.identityDetail)
							.font(.caption)
							.foregroundStyle(.secondary)
							.lineLimit(1)
					}
				}
			}
		}
		.toggleStyle(.checkbox)
		.disabled(model.isClosing)
		.padding(.vertical, 3)
		.listRowBackground(
			RoundedRectangle(cornerRadius: 6)
				.fill((app.wrappedValue.isSelected ? Color.red : .green).opacity(0.15))
				.padding(.vertical, 1)
		)
	}

	private var actionBar: some View {
		HStack(spacing: 16) {
			VStack(alignment: .leading, spacing: 2) {
				Text(selectionText)
					.font(.headline)
				if let status = model.statusText {
					Text(status)
						.font(.caption)
						.lineLimit(2)
						.help(status)
				}
			}

			Spacer()

			if model.isClosing {
				Button("Back to List") {
					model.returnToList()
				}
			}

			Button("Quit Selected Apps") {
				model.requestClosing()
			}
			.buttonStyle(.borderedProminent)
			.disabled(model.isClosing || model.selectedCount == 0)
			.keyboardShortcut(.defaultAction)
		}
		.padding(.horizontal)
		.padding(.vertical, 10)
	}

	private var selectionText: String {
		"\(model.selectedCount) app\(model.selectedCount == 1 ? "" : "s") selected"
	}
}

private struct BottomActionBar<Bar: View>: ViewModifier {
	let usesOpaqueFallback: Bool
	let barContent: () -> Bar

	init(
		usesOpaqueFallback: Bool,
		@ViewBuilder barContent: @escaping () -> Bar
	) {
		self.usesOpaqueFallback = usesOpaqueFallback
		self.barContent = barContent
	}

	func body(content: Content) -> some View {
		if #available(macOS 26, *) {
			content.safeAreaBar(edge: .bottom, spacing: 0) {
				bar
			}
			.scrollEdgeEffectStyle(.soft, for: .bottom)
		} else {
			content.safeAreaInset(edge: .bottom, spacing: 0) {
				bar
			}
		}
	}

	@ViewBuilder
	private var bar: some View {
		if #available(macOS 26, *), !usesOpaqueFallback {
			barContent().glassEffect(.regular, in: .rect(cornerRadius: 18))
		} else {
			barContent().background(Color(nsColor: .windowBackgroundColor))
		}
	}
}
