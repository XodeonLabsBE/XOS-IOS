import PhotosUI
import SwiftUI
import UniformTypeIdentifiers
import UIKit

enum XOSApp: String, CaseIterable, Identifiable {
    case files
    case notes
    case personalize
    case about

    var id: String { rawValue }

    var title: String {
        switch self {
        case .files: "Files"
        case .notes: "Notes"
        case .personalize: "Personalization"
        case .about: "About XOS"
        }
    }

    var icon: String {
        switch self {
        case .files: "folder.fill"
        case .notes: "note.text"
        case .personalize: "paintpalette.fill"
        case .about: "info.circle.fill"
        }
    }

    var subtitle: String {
        switch self {
        case .files: "Bring selected files into XOS"
        case .notes: "Write and export notes"
        case .personalize: "Tune your workspace"
        case .about: "About this XOS companion"
        }
    }
}

struct ContentView: View {
    @AppStorage("xos.notes") private var notes = ""
    @AppStorage("xos.accent") private var accentName = "Sky"
    @AppStorage("xos.dockAtTop") private var dockAtTop = false
    @AppStorage("xos.dockLabels") private var dockLabels = true
    @AppStorage("xos.lightAppearance") private var lightAppearance = false

    @State private var activeApp: XOSApp?
    @State private var launcherVisible = false
    @State private var launcherSearch = ""
    @State private var importedFiles: [URL] = []
    @State private var showFileImporter = false
    @State private var showNoteExporter = false
    @State private var importError: String?
    @State private var wallpaperItem: PhotosPickerItem?
    @State private var wallpaper: UIImage?
    @State private var windowOffset: CGSize = .zero

    private var wallpaperURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("XOS-Wallpaper.jpg")
    }

    private var accent: Color { XOSPalette.color(named: accentName) }

    init() {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("XOS-Wallpaper.jpg")
        _wallpaper = State(initialValue: UIImage(contentsOfFile: url.path))
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                desktopBackground

                VStack(spacing: 0) {
                    if dockAtTop { dock }
                    topBar
                    desktop(availableWidth: geometry.size.width)
                    if !dockAtTop { dock }
                }
                .padding(.horizontal, 14)
                .padding(.top, 8)
                .padding(.bottom, 8)

                if launcherVisible {
                    Color.black.opacity(0.38)
                        .ignoresSafeArea()
                        .onTapGesture { withAnimation(.spring(duration: 0.28)) { launcherVisible = false } }
                    launcher(width: geometry.size.width - 32)
                        .frame(maxWidth: min(geometry.size.width - 32, 620))
                        .transition(.move(edge: dockAtTop ? .top : .bottom).combined(with: .opacity))
                        .zIndex(2)
                }

                if let activeApp {
                    Color.black.opacity(0.26)
                        .ignoresSafeArea()
                        .zIndex(3)
                    XOSWindow(
                        app: activeApp,
                        viewport: geometry.size,
                        offset: $windowOffset,
                        notes: $notes,
                        accentName: $accentName,
                        dockAtTop: $dockAtTop,
                        dockLabels: $dockLabels,
                        lightAppearance: $lightAppearance,
                        wallpaper: $wallpaper,
                        wallpaperItem: $wallpaperItem,
                        files: $importedFiles,
                        onImportFiles: { showFileImporter = true },
                        onExportNote: { showNoteExporter = true },
                        onClose: closeActiveApp
                    )
                    .zIndex(4)
                    .transition(.scale(scale: 0.96).combined(with: .opacity))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onKeyPress(.escape) {
                if activeApp != nil {
                    closeActiveApp()
                    return .handled
                }
                if launcherVisible {
                    withAnimation { launcherVisible = false }
                    return .handled
                }
                return .ignored
            }
            .fileImporter(
                isPresented: $showFileImporter,
                allowedContentTypes: [.item],
                allowsMultipleSelection: true,
                onCompletion: handleFileImport
            )
            .fileExporter(
                isPresented: $showNoteExporter,
                document: NoteFile(text: notes),
                contentType: .plainText,
                defaultFilename: "XOS-Notes",
                onCompletion: handleNoteExport
            )
            .onChange(of: wallpaperItem) { _, item in
                Task { await loadWallpaper(from: item) }
            }
            .alert("XOS", isPresented: errorAlertPresented) {
                Button("OK", role: .cancel) { importError = nil }
            } message: {
                Text(importError ?? "")
            }
        }
        .preferredColorScheme(lightAppearance ? .light : .dark)
        .tint(accent)
    }

    private var desktopBackground: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.055, green: 0.12, blue: 0.18), Color(red: 0.09, green: 0.22, blue: 0.30), Color(red: 0.035, green: 0.075, blue: 0.12)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            if let wallpaper {
                Image(uiImage: wallpaper)
                    .resizable()
                    .scaledToFill()
                    .overlay(Color.black.opacity(0.24))
                    .clipped()
            }
        }
        .ignoresSafeArea()
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(.spring(duration: 0.28)) { launcherVisible.toggle() }
            } label: {
                Label("XOS", systemImage: "sparkle")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            Spacer()
            TimelineView(.periodic(from: .now, by: 30)) { context in
                Text(context.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.88))
                    .lineLimit(1)
            }
            Button {
                withAnimation(.spring(duration: 0.28)) { launcherVisible.toggle() }
            } label: {
                Image(systemName: "square.grid.2x2.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 34)
                    .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open XOS launcher")
        }
        .padding(.horizontal, 14)
        .frame(height: 48)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 17))
        .overlay(RoundedRectangle(cornerRadius: 17).stroke(.white.opacity(0.15), lineWidth: 1))
        .padding(.top, 4)
    }

    private func desktop(availableWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Your XOS workspace")
                    .font(.system(size: availableWidth > 700 ? 30 : 23, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("A personal desktop, ready to go")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.75))
            }
            .padding(.top, 28)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: availableWidth > 700 ? 4 : 2), spacing: 14) {
                ForEach(XOSApp.allCases) { app in
                    appTile(app)
                }
            }
            Spacer(minLength: 0)
            if availableWidth > 700 {
                HStack {
                    Label("Touch ready", systemImage: "hand.tap.fill")
                    Spacer()
                    Label("Mouse and keyboard", systemImage: "keyboard")
                }
                .font(.footnote.weight(.medium))
                .foregroundStyle(.white.opacity(0.72))
                .padding(.bottom, 12)
            }
        }
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func appTile(_ app: XOSApp) -> some View {
        Button { open(app) } label: {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: app.icon)
                    .font(.system(size: 23, weight: .semibold))
                    .foregroundStyle(accent)
                    .frame(width: 46, height: 46)
                    .background(accent.opacity(0.16), in: RoundedRectangle(cornerRadius: 15))
                VStack(alignment: .leading, spacing: 3) {
                    Text(app.title).font(.headline.weight(.semibold))
                    Text(app.subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                }
                .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity, minHeight: 116, alignment: .leading)
            .padding(14)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.13), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .hoverEffect(.lift)
    }

    private var dock: some View {
        HStack(spacing: 8) {
            dockButton(title: "Start", icon: "sparkle") {
                withAnimation(.spring(duration: 0.28)) { launcherVisible.toggle() }
            }
            ForEach([XOSApp.files, .notes, .personalize, .about]) { app in
                dockButton(title: app.title, icon: app.icon) { open(app) }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, dockLabels ? 7 : 9)
        .frame(maxWidth: 620)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.16), lineWidth: 1))
        .frame(maxWidth: .infinity)
        .padding(.vertical, 7)
    }

    private func dockButton(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: dockLabels ? 3 : 0) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .frame(height: 25)
                if dockLabels {
                    Text(title == "Personalization" ? "Settings" : title)
                        .font(.system(size: 9, weight: .medium, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 38)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverEffect(.lift)
        .accessibilityLabel(title)
    }

    private func launcher(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("XOS Launcher").font(.title2.bold())
                    Text("Find a tool in your workspace").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Button { withAnimation { launcherVisible = false } } label: {
                    Image(systemName: "xmark.circle.fill").font(.title2).foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close launcher")
            }
            TextField("Search apps", text: $launcherSearch)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
            let filtered = XOSApp.allCases.filter { launcherSearch.isEmpty || $0.title.localizedCaseInsensitiveContains(launcherSearch) }
            if filtered.isEmpty {
                ContentUnavailableView.search(text: launcherSearch)
                    .frame(height: 130)
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: width > 520 ? 4 : 2), spacing: 10) {
                    ForEach(filtered) { app in
                        Button { open(app) } label: {
                            Label(app.title, systemImage: app.icon)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                                .frame(maxWidth: .infinity, minHeight: 62)
                                .background(accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 15))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 26))
        .overlay(RoundedRectangle(cornerRadius: 26).stroke(.white.opacity(0.16), lineWidth: 1))
        .frame(maxHeight: 460)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: dockAtTop ? .top : .bottom)
        .padding(.horizontal, 16)
        .padding(.vertical, 26)
        .zIndex(2)
    }

    private var errorAlertPresented: Binding<Bool> {
        Binding(get: { importError != nil }, set: { if !$0 { importError = nil } })
    }

    private func open(_ app: XOSApp) {
        withAnimation(.spring(duration: 0.25)) {
            launcherVisible = false
            activeApp = app
            windowOffset = .zero
        }
    }

    private func closeActiveApp() {
        withAnimation(.spring(duration: 0.25)) {
            activeApp = nil
            windowOffset = .zero
        }
    }

    private func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            for url in urls {
                do {
                    let localCopy = try copyImportedFile(url)
                    if !importedFiles.contains(localCopy) { importedFiles.append(localCopy) }
                } catch {
                    importError = "Could not import \(url.lastPathComponent): \(error.localizedDescription)"
                }
            }
        case .failure(let error):
            importError = error.localizedDescription
        }
    }

    private func copyImportedFile(_ source: URL) throws -> URL {
        let hasAccess = source.startAccessingSecurityScopedResource()
        defer { if hasAccess { source.stopAccessingSecurityScopedResource() } }
        let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let destination = directory.appendingPathComponent("\(UUID().uuidString)-\(source.lastPathComponent)")
        try FileManager.default.copyItem(at: source, to: destination)
        return destination
    }

    @MainActor
    private func loadWallpaper(from item: PhotosPickerItem?) async {
        guard let item, let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) else { return }
        do {
            try data.write(to: wallpaperURL, options: .atomic)
            wallpaper = image
        } catch {
            importError = "Could not save the selected wallpaper: \(error.localizedDescription)"
        }
    }

    private func handleNoteExport(_ result: Result<URL, Error>) {
        if case .failure(let error) = result { importError = error.localizedDescription }
    }
}

struct XOSWindow: View {
    let app: XOSApp
    let viewport: CGSize
    @Binding var offset: CGSize
    @Binding var notes: String
    @Binding var accentName: String
    @Binding var dockAtTop: Bool
    @Binding var dockLabels: Bool
    @Binding var lightAppearance: Bool
    @Binding var wallpaper: UIImage?
    @Binding var wallpaperItem: PhotosPickerItem?
    @Binding var files: [URL]
    let onImportFiles: () -> Void
    let onExportNote: () -> Void
    let onClose: () -> Void

    @State private var dragOrigin: CGSize = .zero
    @State private var sizeOrigin: CGSize = .zero
    @State private var userSize: CGSize = .zero

    private var defaultSize: CGSize {
        let width = min(viewport.width - 28, viewport.width > 760 ? 700 : 560)
        let height = min(viewport.height * (viewport.width > 760 ? 0.70 : 0.78), viewport.height - 36)
        return CGSize(width: max(260, width), height: max(340, height))
    }

    private var panelSize: CGSize {
        let minimumWidth = min(280, viewport.width - 24)
        let minimumHeight = min(320, viewport.height - 24)
        let maxWidth = max(minimumWidth, viewport.width - 24)
        let maxHeight = max(minimumHeight, viewport.height - 24)
        return CGSize(
            width: min(max(minimumWidth, userSize == .zero ? defaultSize.width : userSize.width), maxWidth),
            height: min(max(minimumHeight, userSize == .zero ? defaultSize.height : userSize.height), maxHeight)
        )
    }

    private var accent: Color { XOSPalette.color(named: accentName) }

    var body: some View {
        VStack(spacing: 0) {
            titleBar
            Divider().overlay(.white.opacity(0.12))
            ScrollView { windowContent.padding(18) }
            if viewport.width > 760 {
                HStack {
                    Spacer()
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                        .padding(9)
                        .contentShape(Rectangle())
                        .gesture(resizeGesture)
                }
            }
        }
        .frame(width: panelSize.width, height: panelSize.height)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(accent.opacity(0.65), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .shadow(color: .black.opacity(0.36), radius: 25, y: 12)
        .position(
            x: clampedCenter(viewport.width / 2 + offset.width, extent: viewport.width, panel: panelSize.width),
            y: clampedCenter(viewport.height / 2 + offset.height, extent: viewport.height, panel: panelSize.height)
        )
    }

    private var titleBar: some View {
        HStack(spacing: 10) {
            Image(systemName: app.icon).foregroundStyle(accent)
            Text(app.title)
                .font(.headline.weight(.semibold))
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                .gesture(moveGesture)
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.primary)
                    .frame(width: 34, height: 34)
                    .background(.primary.opacity(0.08), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close \(app.title)")
        }
        .padding(.leading, 17)
        .padding(.trailing, 10)
        .padding(.vertical, 9)
        .background(accent.opacity(0.12))
    }

    @ViewBuilder private var windowContent: some View {
        switch app {
        case .files: filesContent
        case .notes: notesContent
        case .personalize: personalizeContent
        case .about: aboutContent
        }
    }

    private var filesContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Files you choose are copied into XOS's private storage.")
                .font(.subheadline).foregroundStyle(.secondary)
            Button(action: onImportFiles) {
                Label("Import files", systemImage: "square.and.arrow.down")
                    .frame(maxWidth: .infinity, minHeight: 48)
            }
            .buttonStyle(.borderedProminent)
            .tint(accent)
            if files.isEmpty {
                ContentUnavailableView("No imported files", systemImage: "folder", description: Text("Choose files in Apple's picker to bring copies into XOS."))
                    .frame(minHeight: 170)
            } else {
                ForEach(files, id: \.self) { url in
                    HStack(spacing: 11) {
                        Image(systemName: "doc.fill").foregroundStyle(accent)
                        Text(url.lastPathComponent.replacingOccurrences(of: "^[0-9A-Fa-f-]{36}-", with: "", options: .regularExpression))
                            .font(.subheadline).lineLimit(2)
                        Spacer(minLength: 6)
                        ShareLink(item: url) {
                            Image(systemName: "square.and.arrow.up").padding(8)
                        }
                        .accessibilityLabel("Share \(url.lastPathComponent)")
                    }
                    .padding(11)
                    .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 13))
                }
            }
        }
    }

    private var notesContent: some View {
        VStack(alignment: .leading, spacing: 13) {
            Text("Notes save automatically on this device. Export a copy whenever you want.")
                .font(.subheadline).foregroundStyle(.secondary)
            TextEditor(text: $notes)
                .scrollContentBackground(.hidden)
                .padding(10)
                .frame(minHeight: 260)
                .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
                .overlay(alignment: .topLeading) {
                    if notes.isEmpty {
                        Text("Write something…")
                            .foregroundStyle(.tertiary)
                            .padding(.horizontal, 15)
                            .padding(.vertical, 18)
                            .allowsHitTesting(false)
                    }
                }
            Button(action: onExportNote) {
                Label("Export note to Files", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .tint(accent)
        }
    }

    private var personalizeContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            Toggle("Use light appearance", isOn: $lightAppearance)
            VStack(alignment: .leading, spacing: 10) {
                Text("Accent color").font(.headline)
                HStack(spacing: 10) {
                    ForEach(XOSPalette.names, id: \.self) { name in
                        Button { accentName = name } label: {
                            Circle().fill(XOSPalette.color(named: name))
                                .frame(width: 32, height: 32)
                                .overlay(Circle().stroke(.primary.opacity(accentName == name ? 0.8 : 0), lineWidth: 3).padding(-4))
                                .accessibilityLabel(name)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            PhotosPicker(selection: $wallpaperItem, matching: .images) {
                Label("Choose wallpaper", systemImage: "photo")
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.bordered)
            Button {
                wallpaper = nil
                wallpaperItem = nil
                let path = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("XOS-Wallpaper.jpg")
                try? FileManager.default.removeItem(at: path)
            } label: {
                Label("Clear wallpaper", systemImage: "xmark")
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.bordered)
            Divider()
            Toggle("Dock at top", isOn: $dockAtTop)
            Toggle("Show dock labels", isOn: $dockLabels)
            Text("Personalization settings and wallpaper stay on this device.")
                .font(.caption).foregroundStyle(.secondary)
        }
        .tint(accent)
    }

    private var aboutContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("XOS for iPhone and iPad", systemImage: "sparkle")
                .font(.title3.bold())
                .foregroundStyle(accent)
            Text("A free, touch-first companion to the XOS desktop, built as a regular iOS app.")
            Text("XOS cannot replace the iOS Home Screen, boot as an operating system, or run Windows .exe applications.")
            Text("Files are selected through Apple's system picker. Local notes, imported copies, and personalization stay in the app container.")
            Link("XOS iOS source and downloads", destination: URL(string: "https://github.com/XodeonLabsBE/XOS-IOS")!)
                .font(.subheadline.weight(.semibold))
        }
        .font(.subheadline)
        .foregroundStyle(.primary)
    }

    private var moveGesture: some Gesture {
        DragGesture(minimumDistance: 1)
            .onChanged { value in
                offset = clampedOffset(CGSize(width: dragOrigin.width + value.translation.width, height: dragOrigin.height + value.translation.height))
            }
            .onEnded { _ in dragOrigin = offset }
    }

    private var resizeGesture: some Gesture {
        DragGesture(minimumDistance: 2)
            .onChanged { value in
                let start = sizeOrigin == .zero ? panelSize : sizeOrigin
                userSize = CGSize(
                    width: min(max(320, start.width + value.translation.width), viewport.width - 24),
                    height: min(max(360, start.height + value.translation.height), viewport.height - 24)
                )
            }
            .onEnded { _ in sizeOrigin = userSize }
    }

    private func clampedOffset(_ value: CGSize) -> CGSize {
        let maxX = max(0, (viewport.width - panelSize.width) / 2)
        let maxY = max(0, (viewport.height - panelSize.height) / 2)
        return CGSize(width: min(max(value.width, -maxX), maxX), height: min(max(value.height, -maxY), maxY))
    }

    private func clampedCenter(_ value: CGFloat, extent: CGFloat, panel: CGFloat) -> CGFloat {
        min(max(value, panel / 2 + 12), extent - panel / 2 - 12)
    }
}

struct NoteFile: FileDocument {
    static var readableContentTypes: [UTType] { [.plainText] }
    var text: String

    init(text: String) { self.text = text }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else { throw CocoaError(.fileReadCorruptFile) }
        text = String(decoding: data, as: UTF8.self)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}

enum XOSPalette {
    static let names = ["Sky", "Mint", "Rose", "Amber", "Violet"]

    static func color(named name: String) -> Color {
        switch name {
        case "Mint": Color(red: 0.34, green: 0.83, blue: 0.62)
        case "Rose": Color(red: 0.98, green: 0.39, blue: 0.55)
        case "Amber": Color(red: 0.97, green: 0.69, blue: 0.28)
        case "Violet": Color(red: 0.69, green: 0.55, blue: 1.0)
        default: Color(red: 0.32, green: 0.77, blue: 0.97)
        }
    }
}
