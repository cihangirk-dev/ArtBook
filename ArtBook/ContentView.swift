//
//  ContentView.swift
//  ArtBook
//
//  Created by Cihangir Kankaya on 21.10.2025.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Paintings.name, ascending: true)],
        animation: .default)
    private var paintings: FetchedResults<Paintings>

    var body: some View {
        NavigationStack {
            List {
                ForEach(paintings) { painting in
                    NavigationLink(destination: DetailsView(painting: painting)) {
                        Text(painting.name ?? "Bilinmiyor")
                    }
                }
                .onDelete(perform: deletePaintings)
            }
            .navigationTitle("Sanat Kitabı")
            .overlay{
                if paintings.isEmpty {
                    VStack {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                            .padding(.bottom, 5)
                        Text("Sanat Kitabınız Boş")
                            .font(.headline)
                        Text("Yeni bir resim eklemek için sağ üstte bulunan '+' butonuna basınız.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: DetailsView()){
                        Image(systemName: "plus")
                    }
                }
            }
        }
    }
    private func deletePaintings(offsets: IndexSet) {
        withAnimation {
            offsets.map { paintings[$0] }.forEach(viewContext.delete)

            do {
                try viewContext.save()
            } catch {
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }
}

#Preview {
    ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
