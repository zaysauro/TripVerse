import SwiftUI

struct PhotoFeedView: View {
    @EnvironmentObject var tripData: TripData
    @State private var activeSheet: ActiveSheet?

    enum ActiveSheet: Identifiable {
        case addPost
        case postDetail(Post)

        var id: Int { hashValue }
    }

    let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            VStack {
                HStack {
                    Spacer()
                    Button(action: {
                        activeSheet = .addPost
                    }) {
                        Label("Adicionar post", systemImage: "plus.circle.fill")
                            .labelStyle(.iconOnly)
                            .font(.title)
                            .padding()
                    }
                }

                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(tripData.posts) { post in
                                Button {
                                    activeSheet = .postDetail(post)
                                } label: {
                                    if let uiImage = UIImage(data: post.imageData) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: UIScreen.main.bounds.width / 2 - 15, height: 150)
                                            .clipped()
                                            .cornerRadius(10)
                                    } else {
                                        Color.gray
                                            .frame(width: UIScreen.main.bounds.width / 2 - 15, height: 150)
                                            .cornerRadius(10)
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Travel Feed")
            .sheet(item: $activeSheet) { sheet in
                switch sheet {
                case .addPost:
                    AddPostView(postData: tripData)
                case .postDetail(let post):
                    PostDetailView(post: post, postData: tripData)
                }
            }
        }
    }
}
