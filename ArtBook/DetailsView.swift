//
//  DetailsView.swift
//  ArtBook
//
//  Created by Cihangir Kankaya on 21.10.2025.
//

import SwiftUI
import CoreData
import PhotosUI

struct DetailsView: View {
    
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    var painting: Paintings?
    
    private enum Field{
        case name, artist, year
    }
    @FocusState private var focusedField: Field?
    
    @State private var name: String = ""
    @State private var artist: String = ""
    @State private var year: String = ""
    @State private var selectedImageItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    
    var body: some View {
        if let painting = painting {
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    
                    if let imageData = painting.image, let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal)
                    } else {
                        Image(systemName: "photo.artframe")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxHeight: 300)
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.secondary)
                            .padding()
                    }
                    
                    VStack(alignment: .leading, spacing: 10) {
                        
                        Text(painting.name ?? "İsimsiz")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        HStack(alignment: .firstTextBaseline) {
                            Text("Sanatçı:")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                            Text(painting.artist ?? "Bilinmiyor")
                                .font(.headline)
                                .fontWeight(.medium)
                        }
                        
                        HStack(alignment: .firstTextBaseline) {
                            Text("Yıl:")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                            Text(String(painting.year))
                                .font(.headline)
                                .fontWeight(.medium)
                        }
                    }
                    .padding(.horizontal)
                    
                }
            }
            .navigationTitle(painting.name ?? "Detay")
            .navigationBarTitleDisplayMode(.inline)
            
        } else {
            
            Form{
                Section(header: Text("Resim")){
                    if let imageData = selectedImageData, let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxWidth: .infinity, maxHeight: 300)
                    }else{
                        Image(systemName: "photo")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxWidth: .infinity, maxHeight: 300)
                            .foregroundStyle(.gray)
                    }
                    PhotosPicker(selection: $selectedImageItem, matching: .images){
                        Text("Resim Seçiniz")
                    }
                }
                
                Section(header: Text("Resim Detayları")){
                    TextField("Eser Adı", text: $name)
                        .focused($focusedField, equals: .name)
                    TextField("Sanatçı Adı", text: $artist)
                        .focused($focusedField, equals: .artist)
                    TextField("Yıl", text: $year)
                        .keyboardType(.numberPad)
                        .focused($focusedField, equals: .year)
                }
                Section{
                    Button("Kaydet"){
                        savePainting()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .frame(maxWidth: .infinity)
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
            .navigationTitle("Yeni Resim")
            .onChange(of: selectedImageItem){_, newValue in
                Task{
                    if let data = try? await newValue?.loadTransferable(type: Data.self) {
                        selectedImageData = data
                    }
                }
            }
            .toolbar{
                ToolbarItemGroup(placement: .keyboard){
                    HStack{
                        Button("Bitti"){
                            focusedField = nil
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(alignment: .trailing)
                }
            }
        }
    }
    
    private func savePainting(){
        let newPainting = Paintings(context: viewContext)
        
        newPainting.name = name
        newPainting.artist = artist
        newPainting.id = UUID()
        newPainting.year = Int32(year) ?? 0
        newPainting.image = selectedImageData
        
        do{
            try viewContext.save()
            dismiss()
        }catch{
            let nsError = error as NSError
            print("Kaydetme Hatası: \(nsError), \(nsError.userInfo)")
        }
    }
}

#Preview {
    DetailsView()
}
