<template>
  <router-view />
</template>

<script setup>
import { onMounted } from 'vue'
import { useUserStore } from './stores/userStore'

const userStore = useUserStore()

// Initialize user data when app starts
onMounted(async () => {
  await userStore.initializeUser()
})
</script>

<style>
/* Global styles are handled in style.css */
</style>
