//
//  CommunityView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct CommunityView: View {
    @State private var posts: [CommunityPost] = []
    @State private var isLoading = false
    @State private var showingAddPost = false
    @State private var newPostText = ""
    
    let dependencyContainer = DependencyContainer.shared
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if isLoading {
                    LoadingView(message: "Carregando comunidade...")
                } else if posts.isEmpty {
                    EmptyState(
                        imageName: "person.3",
                        title: "Nenhuma publicação",
                        message: "Seja o primeiro a compartilhar algo com a comunidade!"
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: Spacing.md) {
                            ForEach(posts, id: \.id) { post in
                                CommunityPostCard(post: post)
                            }
                        }
                        .padding(Spacing.md)
                    }
                }
            }
            .navigationTitle("Comunidade")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddPost = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .task {
                await loadPosts()
            }
            .refreshable {
                await loadPosts()
            }
            .sheet(isPresented: $showingAddPost) {
                AddPostView { postText in
                    Task {
                        await addPost(postText)
                    }
                }
            }
        }
        .appPageBackground()
    }
    
    private func loadPosts() async {
        isLoading = true
        do {
            posts = try await dependencyContainer.communityRepository.getPosts()
        } catch {
            // Handle error
        }
        isLoading = false
    }
    
    private func addPost(_ text: String) async {
        let post = CommunityPost(
            title: "Nova publicação",
            body: text,
            category: .general,
            authorName: "Você",
            authorApartment: "Apto 101",
            createdAt: Date()
        )
        
        do {
            let added = try await dependencyContainer.communityRepository.createPost(post)
            posts.insert(added, at: 0)
        } catch {
            // Handle error
        }
    }
}

// MARK: - Community Post Card
struct CommunityPostCard: View {
    let post: CommunityPost
    
    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: Spacing.md) {
                // Header
                HStack(spacing: Spacing.sm) {
                    Circle()
                        .fill(Color.brandBlue.opacity(0.2))
                        .frame(width: 40, height: 40)
                        .overlay(
                            Image(systemName: "person.fill")
                                .foregroundColor(.brandBlue)
                                .font(.title3)
                        )
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(post.authorName)
                            .font(.headline)
                            .foregroundColor(.text)
                        
                        Text(Formatter.shared.formatRelativeDate(post.createdAt))
                            .font(.caption)
                            .foregroundColor(.secondaryText)
                    }
                    
                    Spacer()
                }
                
                // Title
                Text(post.title)
                    .font(.headline)
                    .foregroundColor(.text)
                
                // Content
                Text(post.body)
                    .font(.body)
                    .foregroundColor(.text)
                
                Divider()
                
                // Actions
                HStack(spacing: Spacing.lg) {
                    HStack(spacing: 4) {
                        Image(systemName: "bubble.left")
                            .foregroundColor(.secondaryText)
                        Text("Comentar")
                            .font(.caption)
                            .foregroundColor(.secondaryText)
                    }
                    
                    Spacer()
                }
            }
        }
    }
}

// MARK: - Add Post View
struct AddPostView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var postText = ""
    @State private var isPosting = false
    @State private var selectedApartment: Apartment?
    @State private var showingApartmentPicker = false
    
    let onPost: (String) -> Void
    
    var body: some View {
        NavigationStack {
            VStack(spacing: Spacing.md) {
                Text("Compartilhe algo com a comunidade")
                    .font(.headline)
                    .foregroundColor(.text)

                if StaffRoleHelper.requiresApartmentSelection {
                    Button {
                        showingApartmentPicker = true
                    } label: {
                        HStack {
                            Text("Apartamento")
                                .foregroundColor(.text)
                            Spacer()
                            Text(selectedApartment.map { "\($0.building) · Apto \($0.number)" } ?? "Selecionar")
                                .foregroundColor(selectedApartment == nil ? .secondaryText : .brandBlue)
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondaryText)
                        }
                        .padding()
                        .background(Color.secondaryBackground)
                        .cornerRadius(CornerRadius.md)
                    }
                    .accessibilityIdentifier("staff.apartmentPicker")
                }
                
                TextField("O que você gostaria de compartilhar?", text: $postText, axis: .vertical)
                    .lineLimit(3...8)
                    .textFieldStyle(.roundedBorder)
                    .padding()
                
                Spacer()
                
                PrimaryButton(
                    title: "Publicar",
                    action: {
                        postContent()
                    },
                    isLoading: isPosting,
                    isDisabled: postText.isEmpty || (StaffRoleHelper.requiresApartmentSelection && selectedApartment == nil)
                )
                .padding(.horizontal, Spacing.md)
            }
            .padding(Spacing.md)
            .navigationTitle("Nova publicação")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingApartmentPicker) {
                ApartmentSearchSheet(selectedApartment: $selectedApartment)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func postContent() {
        isPosting = true
        onPost(postText)
        dismiss()
    }
}

#Preview {
    NavigationStack {
        CommunityView()
    }
}
