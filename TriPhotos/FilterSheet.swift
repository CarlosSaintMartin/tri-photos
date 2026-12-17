import SwiftUI

struct FilterSheet: View {
    @EnvironmentObject var model: TriModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Type") {
                    row(.all)
                    row(.screenshots)
                    row(.videos)
                }
                if !model.months.isEmpty {
                    Section("Un mois") {
                        ForEach(model.months, id: \.storageKey) { row($0) }
                    }
                }
            }
            .navigationTitle("Filtre")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Fermer") { dismiss() } }
            }
        }
    }

    private func row(_ f: PhotoFilter) -> some View {
        Button {
            model.setFilter(f)
            dismiss()
        } label: {
            HStack {
                Text(f.title).foregroundStyle(.primary)
                Spacer()
                if model.filter == f { Image(systemName: "checkmark") }
            }
        }
    }
}
