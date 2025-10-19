<template>
  <div class="motivational-quote">
    <div class="bg-gradient-to-r from-purple-600 to-blue-600 rounded-2xl p-6 text-white shadow-lg">
      <div class="flex items-start gap-4">
        <div class="flex-shrink-0">
          <div class="w-12 h-12 bg-white/20 rounded-xl flex items-center justify-center">
            <svg class="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 8h10M7 12h4m1 8l-4-4H5a2 2 0 01-2-2V6a2 2 0 012-2h14a2 2 0 012 2v8a2 2 0 01-2 2h-3l-4 4z" />
            </svg>
          </div>
        </div>
        <div class="flex-1">
          <blockquote class="text-lg font-medium mb-2 italic">
            "{{ quote.text }}"
          </blockquote>
          <div class="flex items-center justify-between">
            <cite class="text-sm text-white/80">
              — {{ quote.author }}
            </cite>
            <button 
              @click="refreshQuote" 
              class="text-white/60 hover:text-white transition-colors"
              title="Get new quote"
            >
              <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15" />
              </svg>
            </button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'

const quotes = [
  {
    text: "The limits of my language mean the limits of my world.",
    author: "Ludwig Wittgenstein"
  },
  {
    text: "Learning another language is not only learning different words for the same things, but learning another way to think about things.",
    author: "Flora Lewis"
  },
  {
    text: "Language is the road map of a culture. It tells you where its people come from and where they are going.",
    author: "Rita Mae Brown"
  },
  {
    text: "One language sets you in a corridor for life. Two languages open every door along the way.",
    author: "Frank Smith"
  },
  {
    text: "The more languages you know, the more you are human.",
    author: "Tomáš Garrigue Masaryk"
  },
  {
    text: "Language is the blood of the soul into which thoughts run and out of which they grow.",
    author: "Oliver Wendell Holmes"
  },
  {
    text: "To have another language is to possess a second soul.",
    author: "Charlemagne"
  },
  {
    text: "Language is not a genetic gift, it is a social gift. Learning a new language is becoming a member of the club - the community of speakers of that language.",
    author: "Frank Smith"
  },
  {
    text: "The beautiful thing about learning is that nobody can take it away from you.",
    author: "B.B. King"
  },
  {
    text: "Education is not preparation for life; education is life itself.",
    author: "John Dewey"
  }
]

const quote = ref(quotes[0])

const refreshQuote = () => {
  const currentIndex = quotes.findIndex(q => q.text === quote.value.text)
  let newIndex
  do {
    newIndex = Math.floor(Math.random() * quotes.length)
  } while (newIndex === currentIndex && quotes.length > 1)
  
  quote.value = quotes[newIndex]
}

onMounted(() => {
  // Set a random quote on mount
  const randomIndex = Math.floor(Math.random() * quotes.length)
  quote.value = quotes[randomIndex]
})
</script>

<style scoped>
.motivational-quote {
  @apply w-full;
}

blockquote {
  @apply relative;
}

blockquote::before {
  content: '"';
  @apply absolute -left-2 -top-2 text-4xl text-white/30 font-serif;
}
</style>
