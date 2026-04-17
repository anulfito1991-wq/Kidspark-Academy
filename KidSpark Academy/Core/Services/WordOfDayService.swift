//
//  WordOfDayService.swift
//  KidSpark Academy
//
//  Provides an age-appropriate Word of the Day that rotates every calendar day.
//  All data is local — no network calls, no tracking.
//

import Foundation

struct WordOfDay {
    let word: String
    let pronunciation: String   // e.g. "BIG-ger"
    let partOfSpeech: String    // noun, verb, adjective, …
    let definition: String
    let exampleSentence: String
    let emoji: String
}

final class WordOfDayService {

    static let shared = WordOfDayService()
    private init() {}

    func todaysWord(for tier: AgeTier) -> WordOfDay {
        let bank = wordBank(for: tier)
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return bank[(dayOfYear - 1) % bank.count]
    }

    // MARK: - Word Banks

    private func wordBank(for tier: AgeTier) -> [WordOfDay] {
        switch tier {
        case .sparkStarters:   return sparkStartersWords
        case .juniorLearners:  return juniorLearnersWords
        case .academyScholars: return academyScholarsWords
        }
    }

    // MARK: Spark Starters (ages 4–6) — simple, concrete, fun

    private let sparkStartersWords: [WordOfDay] = [
        WordOfDay(word: "Brave",      pronunciation: "BRAYV",       partOfSpeech: "adjective",
                  definition: "Not afraid to do hard or scary things.",
                  exampleSentence: "The brave little mouse crossed the big room all by himself.",
                  emoji: "🦁"),
        WordOfDay(word: "Giggle",     pronunciation: "GIG-ul",      partOfSpeech: "verb",
                  definition: "To laugh in a soft, silly way.",
                  exampleSentence: "The baby giggled when the puppy licked her nose.",
                  emoji: "😄"),
        WordOfDay(word: "Fluffy",     pronunciation: "FLUF-ee",     partOfSpeech: "adjective",
                  definition: "Soft and light like a cloud or cotton.",
                  exampleSentence: "The fluffy bunny hopped across the garden.",
                  emoji: "🐇"),
        WordOfDay(word: "Shimmer",    pronunciation: "SHIM-er",     partOfSpeech: "verb",
                  definition: "To shine with a soft, flickering light.",
                  exampleSentence: "The stars shimmer in the night sky.",
                  emoji: "✨"),
        WordOfDay(word: "Grumpy",     pronunciation: "GRUM-pee",    partOfSpeech: "adjective",
                  definition: "Feeling a little cranky or unhappy.",
                  exampleSentence: "The bear was grumpy when he woke up from his nap.",
                  emoji: "😤"),
        WordOfDay(word: "Leap",       pronunciation: "LEEP",        partOfSpeech: "verb",
                  definition: "To jump high or far.",
                  exampleSentence: "The frog leaped from the lily pad into the pond.",
                  emoji: "🐸"),
        WordOfDay(word: "Cozy",       pronunciation: "KOH-zee",     partOfSpeech: "adjective",
                  definition: "Warm, comfortable, and snug.",
                  exampleSentence: "She felt cozy reading her book under a blanket.",
                  emoji: "🛋️"),
        WordOfDay(word: "Dazzle",     pronunciation: "DAZ-ul",      partOfSpeech: "verb",
                  definition: "To impress or amaze someone.",
                  exampleSentence: "The fireworks dazzled everyone at the party.",
                  emoji: "🎆"),
        WordOfDay(word: "Snuggle",    pronunciation: "SNUG-ul",     partOfSpeech: "verb",
                  definition: "To curl up close to someone for warmth or comfort.",
                  exampleSentence: "The kittens snuggled together to stay warm.",
                  emoji: "🐱"),
        WordOfDay(word: "Wonder",     pronunciation: "WUN-der",     partOfSpeech: "verb/noun",
                  definition: "To think curiously about something; a feeling of amazement.",
                  exampleSentence: "Maya looked at the rainbow and felt a sense of wonder.",
                  emoji: "🌈"),
        WordOfDay(word: "Sprinkle",   pronunciation: "SPRIN-kul",   partOfSpeech: "verb",
                  definition: "To scatter small drops or bits of something.",
                  exampleSentence: "He sprinkled glitter on his painting.",
                  emoji: "🌟"),
        WordOfDay(word: "Cheerful",   pronunciation: "CHEER-ful",   partOfSpeech: "adjective",
                  definition: "Noticeably happy and optimistic.",
                  exampleSentence: "The cheerful girl smiled at everyone she passed.",
                  emoji: "😊"),
        WordOfDay(word: "Curious",    pronunciation: "KYOOR-ee-us", partOfSpeech: "adjective",
                  definition: "Eager to learn or find out about things.",
                  exampleSentence: "The curious cat peered into every box.",
                  emoji: "🔍"),
        WordOfDay(word: "Gentle",     pronunciation: "JEN-tul",     partOfSpeech: "adjective",
                  definition: "Soft, kind, and careful.",
                  exampleSentence: "She was gentle when she held the tiny bird.",
                  emoji: "🕊️"),
        WordOfDay(word: "Twirl",      pronunciation: "TWERL",       partOfSpeech: "verb",
                  definition: "To spin around quickly and lightly.",
                  exampleSentence: "She twirled in her new dress and laughed.",
                  emoji: "🩰"),
    ]

    // MARK: Junior Learners (ages 7–9) — richer vocabulary

    private let juniorLearnersWords: [WordOfDay] = [
        WordOfDay(word: "Enormous",    pronunciation: "ih-NOR-mus",     partOfSpeech: "adjective",
                  definition: "Very, very large — much bigger than normal.",
                  exampleSentence: "The enormous elephant splashed water with its trunk.",
                  emoji: "🐘"),
        WordOfDay(word: "Persevere",   pronunciation: "per-suh-VEER",   partOfSpeech: "verb",
                  definition: "To keep going even when something is hard.",
                  exampleSentence: "She persevered with the puzzle until every piece was in place.",
                  emoji: "💪"),
        WordOfDay(word: "Ancient",     pronunciation: "AYN-shunt",      partOfSpeech: "adjective",
                  definition: "Very, very old — from a long time ago.",
                  exampleSentence: "The ancient castle had stood for over 800 years.",
                  emoji: "🏰"),
        WordOfDay(word: "Vibrant",     pronunciation: "VY-brunt",       partOfSpeech: "adjective",
                  definition: "Bright, full of energy or colour.",
                  exampleSentence: "The market was vibrant with colourful fruit and lively music.",
                  emoji: "🎨"),
        WordOfDay(word: "Transparent", pronunciation: "trans-PAIR-unt",  partOfSpeech: "adjective",
                  definition: "Clear enough to see through.",
                  exampleSentence: "The glass was so transparent you could see the fish inside.",
                  emoji: "🔭"),
        WordOfDay(word: "Hesitate",    pronunciation: "HEZ-ih-tayt",    partOfSpeech: "verb",
                  definition: "To pause before doing something because you are unsure.",
                  exampleSentence: "He hesitated before jumping into the cold pool.",
                  emoji: "🤔"),
        WordOfDay(word: "Exquisite",   pronunciation: "ek-SKWIZ-it",    partOfSpeech: "adjective",
                  definition: "Extremely beautiful or delicate.",
                  exampleSentence: "The jeweller made an exquisite necklace from tiny gems.",
                  emoji: "💎"),
        WordOfDay(word: "Catastrophe", pronunciation: "kuh-TAS-truh-fee", partOfSpeech: "noun",
                  definition: "A sudden disaster or very bad event.",
                  exampleSentence: "Forgetting her lines was a catastrophe for the nervous actor.",
                  emoji: "🌪️"),
        WordOfDay(word: "Abundant",    pronunciation: "uh-BUN-dunt",    partOfSpeech: "adjective",
                  definition: "More than enough; plentiful.",
                  exampleSentence: "After the rain, the garden had abundant flowers.",
                  emoji: "🌸"),
        WordOfDay(word: "Peculiar",    pronunciation: "pih-KYOOL-yer",  partOfSpeech: "adjective",
                  definition: "Strange or unusual in an interesting way.",
                  exampleSentence: "The peculiar noise coming from the attic made us curious.",
                  emoji: "🔮"),
        WordOfDay(word: "Diligent",    pronunciation: "DIL-ih-jent",    partOfSpeech: "adjective",
                  definition: "Working hard and carefully.",
                  exampleSentence: "The diligent student read every page twice.",
                  emoji: "📚"),
        WordOfDay(word: "Cherish",     pronunciation: "CHER-ish",       partOfSpeech: "verb",
                  definition: "To care for and value something or someone deeply.",
                  exampleSentence: "She cherished the photo of her grandmother.",
                  emoji: "❤️"),
        WordOfDay(word: "Tranquil",    pronunciation: "TRAN-kwil",      partOfSpeech: "adjective",
                  definition: "Calm, quiet, and peaceful.",
                  exampleSentence: "The lake was tranquil at sunrise.",
                  emoji: "🌅"),
        WordOfDay(word: "Marvellous",  pronunciation: "MAR-vuh-lus",    partOfSpeech: "adjective",
                  definition: "Wonderful; causing great wonder or surprise.",
                  exampleSentence: "The circus put on a marvellous show.",
                  emoji: "🎪"),
        WordOfDay(word: "Venture",     pronunciation: "VEN-cher",       partOfSpeech: "verb/noun",
                  definition: "To go somewhere new or take a risk.",
                  exampleSentence: "They ventured deep into the forest to find the waterfall.",
                  emoji: "🗺️"),
    ]

    // MARK: Academy Scholars (ages 10–13) — SAT-level vocabulary

    private let academyScholarsWords: [WordOfDay] = [
        WordOfDay(word: "Resilience",   pronunciation: "rih-ZIL-ee-ents",  partOfSpeech: "noun",
                  definition: "The ability to recover quickly from difficulties.",
                  exampleSentence: "Her resilience after the setback inspired the whole team.",
                  emoji: "🌱"),
        WordOfDay(word: "Ambiguous",    pronunciation: "am-BIG-yoo-us",    partOfSpeech: "adjective",
                  definition: "Open to more than one interpretation; not clear.",
                  exampleSentence: "The ending of the novel was deliberately ambiguous.",
                  emoji: "❓"),
        WordOfDay(word: "Eloquent",     pronunciation: "EL-oh-kwent",      partOfSpeech: "adjective",
                  definition: "Fluent and persuasive in speaking or writing.",
                  exampleSentence: "Her eloquent speech moved the entire audience.",
                  emoji: "🎤"),
        WordOfDay(word: "Scrutinize",   pronunciation: "SKROO-tih-nize",   partOfSpeech: "verb",
                  definition: "To examine something very carefully and critically.",
                  exampleSentence: "The scientist scrutinized each sample under the microscope.",
                  emoji: "🔬"),
        WordOfDay(word: "Altruistic",   pronunciation: "al-troo-IS-tik",   partOfSpeech: "adjective",
                  definition: "Showing concern for the well-being of others with no self-interest.",
                  exampleSentence: "Her altruistic decision to donate her prize money surprised everyone.",
                  emoji: "🤝"),
        WordOfDay(word: "Ephemeral",    pronunciation: "ih-FEM-er-ul",     partOfSpeech: "adjective",
                  definition: "Lasting for only a short time.",
                  exampleSentence: "Cherry blossoms are beautiful but ephemeral.",
                  emoji: "🌸"),
        WordOfDay(word: "Paradox",      pronunciation: "PAIR-uh-doks",     partOfSpeech: "noun",
                  definition: "A statement that seems contradictory but may be true.",
                  exampleSentence: "'The more you learn, the more you realise you don't know' is a paradox.",
                  emoji: "♾️"),
        WordOfDay(word: "Meticulous",   pronunciation: "meh-TIK-yoo-lus",  partOfSpeech: "adjective",
                  definition: "Showing great attention to detail; very careful.",
                  exampleSentence: "The architect's meticulous plans left nothing to chance.",
                  emoji: "📐"),
        WordOfDay(word: "Tenacious",    pronunciation: "teh-NAY-shus",     partOfSpeech: "adjective",
                  definition: "Holding firmly to a goal or belief; not giving up easily.",
                  exampleSentence: "The tenacious climber reached the summit despite the storm.",
                  emoji: "⛰️"),
        WordOfDay(word: "Superfluous",  pronunciation: "soo-PER-floo-us",  partOfSpeech: "adjective",
                  definition: "Unnecessary; more than what is needed.",
                  exampleSentence: "The editor removed the superfluous adjectives to tighten the prose.",
                  emoji: "✂️"),
        WordOfDay(word: "Corroborate",  pronunciation: "kuh-ROB-uh-rayt",  partOfSpeech: "verb",
                  definition: "To confirm or support a statement with evidence.",
                  exampleSentence: "Witnesses corroborated the scientist's findings.",
                  emoji: "📋"),
        WordOfDay(word: "Inevitable",   pronunciation: "ih-NEV-ih-tuh-bul", partOfSpeech: "adjective",
                  definition: "Certain to happen; impossible to avoid.",
                  exampleSentence: "Change is inevitable as technology evolves.",
                  emoji: "⏳"),
        WordOfDay(word: "Nuance",       pronunciation: "NOO-ahnts",        partOfSpeech: "noun",
                  definition: "A subtle difference in meaning or expression.",
                  exampleSentence: "Understanding the nuance of the poem required re-reading it carefully.",
                  emoji: "🖌️"),
        WordOfDay(word: "Pragmatic",    pronunciation: "prag-MAT-ik",      partOfSpeech: "adjective",
                  definition: "Dealing with things sensibly and realistically.",
                  exampleSentence: "She took a pragmatic approach and chose the solution that actually worked.",
                  emoji: "⚙️"),
        WordOfDay(word: "Vindicate",    pronunciation: "VIN-dih-kayt",     partOfSpeech: "verb",
                  definition: "To clear someone from blame or suspicion.",
                  exampleSentence: "New evidence fully vindicated the wrongly accused student.",
                  emoji: "⚖️"),
    ]
}
