//
//  DocumentsView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct DocumentsView: View {
    @State private var selectedCategory: DocumentCategory = .rules
    @State private var documents: [Document] = []
    @State private var isLoading = false
    @State private var selectedDocument: Document?
    
    let dependencyContainer = DependencyContainer.shared
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Category selector
                Picker("Categoria", selection: $selectedCategory) {
                    ForEach(DocumentCategory.allCases, id: \.self) { category in
                        Text(category.displayName).tag(category)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, Spacing.md)
                .padding(.top, Spacing.sm)
                
                // Content
                Group {
                    if isLoading {
                        LoadingView(message: "Carregando documentos...")
                    } else if filteredDocuments.isEmpty {
                        EmptyState(
                            imageName: "doc",
                            title: "Nenhum documento",
                            message: "Não há documentos disponíveis nesta categoria."
                        )
                    } else {
                        List {
                            ForEach(filteredDocuments, id: \.id) { document in
                                Card(padding: 0) {
                                    DocumentRow(document: document)
                                }
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        selectedDocument = document
                                    }
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                    .listRowInsets(EdgeInsets(top: 5, leading: Spacing.page, bottom: 5, trailing: Spacing.page))
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                        .background(Color.background)
                    }
                }
            }
            .navigationTitle("Documentos")
            .navigationBarTitleDisplayMode(.large)
            .task {
                await loadDocuments()
            }
            .refreshable {
                await loadDocuments()
            }
            .sheet(item: $selectedDocument) { document in
                DocumentDetailView(document: document)
            }
        }
        .appPageBackground()
    }
    
    private var filteredDocuments: [Document] {
        return documents.filter { $0.category == selectedCategory }
    }
    
    private func loadDocuments() async {
        isLoading = true
        do {
            documents = try await dependencyContainer.documentRepository.getDocuments()
        } catch {
            // Handle error
        }
        isLoading = false
    }
}

// MARK: - Document Row
struct DocumentRow: View {
    let document: Document
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            // Icon
            ZStack {
                Circle()
                    .fill(categoryColor.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: document.category.iconName)
                    .foregroundColor(categoryColor)
                    .font(.title3)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(document.title)
                    .font(.headline)
                    .foregroundColor(.text)
                
                Text(document.category.displayName)
                    .font(.caption)
                    .foregroundColor(.secondaryText)
                
                Text(Formatter.shared.formatDate(document.date))
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondaryText)
        }
        .padding(.vertical, Spacing.sm)
    }
    
    private var categoryColor: Color {
        switch document.category {
        case .rules: return Color.brandOrange
        case .meetingMinutes: return Color.brandBlue
        case .financialReports: return Color.brandGreen
        case .regulations: return Color.brandRed
        case .notices: return Color(red: 0.6, green: 0.0, blue: 0.8)
        case .contracts: return Color(red: 0.8, green: 0.4, blue: 0.0)
        case .forms: return Color.gray
        }
    }
}

// MARK: - Document Detail View
struct DocumentDetailView: View {
    let document: Document
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.xl) {
                    // Header
                    VStack(spacing: Spacing.md) {
                        ZStack {
                            Circle()
                                .fill(categoryColor.opacity(0.15))
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: document.category.iconName)
                                .foregroundColor(categoryColor)
                                .font(.largeTitle)
                        }
                        
                        Text(document.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.text)
                    }
                    
                    Divider()
                    
                    // Details
                    VStack(spacing: Spacing.md) {
                        DetailRow(label: "Categoria", value: document.category.displayName)
                        DetailRow(label: "Enviado em", value: Formatter.shared.formatDate(document.date))
                        DetailRow(label: "Tipo", value: document.fileType)
                        DetailRow(label: "Tamanho", value: "\(document.fileSize) bytes")
                    }
                    
                    Spacer()
                    
                    // Download button
                    PrimaryButton(
                        title: "Baixar documento",
                        action: {
                            // Download action
                        }
                    )
                    .padding(.horizontal, Spacing.md)
                }
                .padding(Spacing.md)
            }
            .navigationTitle("Detalhes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fechar") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var categoryColor: Color {
        switch document.category {
        case .rules: return Color.brandOrange
        case .meetingMinutes: return Color.brandBlue
        case .financialReports: return Color.brandGreen
        case .regulations: return Color.brandRed
        case .notices: return Color(red: 0.6, green: 0.0, blue: 0.8)
        case .contracts: return Color(red: 0.8, green: 0.4, blue: 0.0)
        case .forms: return Color.gray
        }
    }
}

#Preview {
    NavigationStack {
        DocumentsView()
    }
}
