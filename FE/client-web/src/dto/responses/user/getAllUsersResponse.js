import { UserResponse } from './userResponse.js'

export class GetAllUsersResponse {
  constructor(data) {
    this.content = (data.content || []).map(user => new UserResponse(user))
    this.totalElements = data.totalElements || 0
    this.totalPages = data.totalPages || 0
    this.size = data.size || 10
    this.number = data.number || 0
    this.first = data.first || true
    this.last = data.last || true
    this.numberOfElements = data.numberOfElements || 0
  }

  // Get current page (0-based to 1-based)
  get currentPage() {
    return this.number + 1
  }

  // Check if there are more pages
  get hasNext() {
    return !this.last
  }

  // Check if there are previous pages
  get hasPrevious() {
    return !this.first
  }

  // Get total number of users
  get totalUsers() {
    return this.totalElements
  }

  // Get users for current page
  get users() {
    return this.content
  }

  // Get verified users count
  get verifiedUsersCount() {
    return this.content.filter(user => user.emailVerified).length
  }

  // Get unverified users count
  get unverifiedUsersCount() {
    return this.content.filter(user => !user.emailVerified).length
  }

  // Get pagination info
  get paginationInfo() {
    const start = this.number * this.size + 1
    const end = Math.min((this.number + 1) * this.size, this.totalElements)
    
    return {
      start,
      end,
      total: this.totalElements,
      currentPage: this.currentPage,
      totalPages: this.totalPages,
      hasNext: this.hasNext,
      hasPrevious: this.hasPrevious
    }
  }
}
