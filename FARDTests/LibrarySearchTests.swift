//
//  LibrarySearchTests.swift
//  FARDTests
//

import Testing
@testable import FARD

/// Checks the library search and the favorites filter.
@MainActor
struct LibrarySearchTests {

    @Test func emptySearchMatchesEverything() {
        #expect(LibraryViewModel.text("رَبِّ اشْرَحْ لِي صَدْرِي", matches: ""))
        #expect(LibraryViewModel.text("رَبِّ اشْرَحْ لِي صَدْرِي", matches: "   "))
    }

    @Test func searchIgnoresHarakat() {
        // The saved text has tashkeel, the search text does not.
        #expect(LibraryViewModel.text("اللَّهُمَّ إِنِّي أَسْأَلُكَ", matches: "اللهم"))
    }

    @Test func searchTreatsHamzaAlefAsPlainAlef() {
        #expect(LibraryViewModel.text("أسألك علمًا نافعًا", matches: "اسالك"))
    }

    @Test func searchDoesNotMatchMissingWords() {
        #expect(!LibraryViewModel.text("رب اشرح لي صدري", matches: "رزقا"))
    }

    @Test func favoritesFilterShowsOnlyFavorites() {
        let favorite = Dua(text: "first", isFavorite: true)
        let normal = Dua(text: "second")
        let viewModel = LibraryViewModel()

        viewModel.filter = .favorites
        let visible = viewModel.visibleDuas(from: [favorite, normal])

        #expect(visible.count == 1)
        #expect(visible.first?.text == "first")
    }

    @Test func favoritesComeFirst() {
        let newest = Dua(text: "newest")
        let favorite = Dua(text: "favorite", isFavorite: true)
        let oldest = Dua(text: "oldest")

        let visible = LibraryViewModel().visibleDuas(from: [newest, favorite, oldest])

        #expect(visible.map(\.text) == ["favorite", "newest", "oldest"])
    }
}
