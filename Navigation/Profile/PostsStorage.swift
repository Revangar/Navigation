import Foundation
import StorageService

struct PostsStorage {
    static let posts: [Post] = [
        Post(
            author: L10n.tr("post.netology.author"),
            description: L10n.tr("post.netology.description"),
            image: "post1",
            likes: 766,
            views: 893
        ),
        Post(
            author: "vedmak.official",
            description: L10n.tr("post.witcher.description"),
            image: "post2",
            likes: 240,
            views: 312
        ),
        Post(
            author: "appleinsider.ru", 
            description: L10n.tr("post.apple.description"),
            image: "post3",
            likes: 156,
            views: 289
        ),
        Post(
            author: "swift.programming",
            description: L10n.tr("post.swift.description"),
            image: "post4",
            likes: 324,
            views: 445
        )
    ]
}
