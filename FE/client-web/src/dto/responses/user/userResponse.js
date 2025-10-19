export class UserResponse {
  constructor(data) {
    this.id = data.id || null
    this.username = data.username || ''
    this.email = data.email || ''
    this.emailVerified = data.emailVerified || false
    // Handle both 'createdAt' and 'createAt' field names from API
    this.createdAt = data.createdAt ? new Date(data.createdAt) : 
                    data.createAt ? new Date(data.createAt) : null
  }

  // Get user's display name (username or email)
  get displayName() {
    return this.username || this.email || 'Unknown User'
  }

  // Get user's initial for avatar
  get initial() {
    const name = this.username || this.email || ''
    return name.charAt(0).toUpperCase()
  }

  // Check if user is active (has verified email)
  get isActive() {
    return this.emailVerified
  }

  // Format creation date
  get formattedCreatedAt() {
    if (!this.createdAt) return 'N/A'
    return this.createdAt.toLocaleDateString('vi-VN', {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit'
    })
  }

  // Get status text
  get statusText() {
    return this.emailVerified ? 'Đã xác thực' : 'Chưa xác thực'
  }

  // Get status class for styling
  get statusClass() {
    return this.emailVerified 
      ? 'bg-green-100 text-green-800' 
      : 'bg-yellow-100 text-yellow-800'
  }
}
