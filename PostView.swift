import SwiftUI
import PhotosUI

struct Post: Identifiable, Codable, Equatable {
    let id: UUID
    var imageData: Data
    var caption: String
    var date: Date
    
    init(id: UUID = UUID(), imageData: Data, caption: String, date: Date = Date()) {
        self.id = id
        self.imageData = imageData
        self.caption = caption
        self.date = date
    }
}

@MainActor
class PostData: ObservableObject {
    @Published var posts: [Post] = []
    
    private let fileURL: URL = {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        return paths[0].appendingPathComponent("posts.json")
    }()
    
    init() {
        loadPosts()
    }
    
    func loadPosts() {
        do {
            let data = try Data(contentsOf: fileURL)
            let decoded = try JSONDecoder().decode([Post].self, from: data)
            posts = decoded.sorted { $0.date > $1.date }
        } catch {
            posts = []
            print("Failed to load posts: \(error)")
        }
    }
    
    func savePosts() {
        do {
            let data = try JSONEncoder().encode(posts)
            try data.write(to: fileURL)
        } catch {
            print("Failed to save posts: \(error)")
        }
    }
    
    func addPost(_ post: Post) {
        posts.insert(post, at: 0)
        savePosts()
    }
    
    func updatePost(_ post: Post) {
        if let index = posts.firstIndex(where: { $0.id == post.id }) {
            posts[index] = post
            savePosts()
        }
    }
    
    func deletePost(_ post: Post) {
        posts.removeAll(where: { $0.id == post.id })
        savePosts()
    }
}

struct PostView: View {
    @StateObject private var postData = PostData()
    @State private var showingImagePicker = false
    @State private var selectedImage: UIImage?
    @State private var captionText = ""
    @State private var showingPostDetail: Post?
    @State private var showingAddPostSheet = false
    
    var body: some View {
        NavigationStack {
            VStack {
                List {
                    ForEach(postData.posts) { post in
                        Button {
                            showingPostDetail = post
                        } label: {
                            HStack {
                                if let uiImage = UIImage(data: post.imageData) {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 80, height: 80)
                                        .clipped()
                                        .cornerRadius(8)
                                }
                                VStack(alignment: .leading) {
                                    Text(post.caption)
                                        .font(.headline)
                                    Text(post.date, style: .date)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                Spacer()
                            }
                        }
                    }
                    .onDelete(perform: deletePost)
                }
                
                Button(action: {
                    showingAddPostSheet = true
                }) {
                    Label("Adicionar Post", systemImage: "plus.circle.fill")
                        .font(.title3)
                        .padding()
                }
            }
            .navigationTitle("Posts")
            .sheet(item: $showingPostDetail) { post in
                PostDetailView(post: post, postData: postData)
            }
            .sheet(isPresented: $showingAddPostSheet) {
                AddPostView(postData: postData)
            }
        }
    }
    
    func deletePost(at offsets: IndexSet) {
        for index in offsets {
            let post = postData.posts[index]
            postData.deletePost(post)
        }
    }
}

struct AddPostView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var postData: PostData
    @State private var caption = ""
    @State private var selectedImage: UIImage?
    @State private var showingImagePicker = false
    
    var body: some View {
        NavigationStack {
            Form {
                Button {
                    showingImagePicker = true
                } label: {
                    if let selectedImage = selectedImage {
                        Image(uiImage: selectedImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 300)
                    } else {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8)
                                .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [5]))
                                .frame(height: 200)
                            Text("Toque para escolher imagem")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .accessibilityLabel("Selecionar imagem para o post")
                
                TextField("Legenda", text: $caption)
            }
            .navigationTitle("Novo Post")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        savePost()
                    }
                    .disabled(selectedImage == nil || caption.isEmpty)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(image: $selectedImage)
            }
        }
    }
    
    func savePost() {
        guard let selectedImage = selectedImage,
              let imageData = selectedImage.jpegData(compressionQuality: 0.8) else { return }
        let newPost = Post(imageData: imageData, caption: caption)
        postData.addPost(newPost)
        dismiss()
    }
}

struct PostDetailView: View {
    @Environment(\.dismiss) var dismiss
    @State var post: Post
    @ObservedObject var postData: PostData
    @State private var caption: String = ""
    
    var body: some View {
        NavigationStack {
            VStack {
                if let uiImage = UIImage(data: post.imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxHeight: 400)
                        .padding()
                }
                TextEditor(text: $caption)
                    .padding()
                    .border(Color.gray.opacity(0.4), width: 1)
                Spacer()
            }
            .navigationTitle("Detalhes do Post")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        saveChanges()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fechar") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                caption = post.caption
            }
        }
    }
    
    func saveChanges() {
        post.caption = caption
        postData.updatePost(post)
        dismiss()
    }
}

// MARK: ImagePicker helper

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .images
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) { }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            guard let provider = results.first?.itemProvider else { return }
            if provider.canLoadObject(ofClass: UIImage.self) {
                provider.loadObject(ofClass: UIImage.self) { image, _ in
                    DispatchQueue.main.async {
                        self.parent.image = image as? UIImage
                    }
                }
            }
        }
    }
}

#Preview {
    PostView()
}
