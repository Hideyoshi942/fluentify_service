export class GetAllUsersRequest {
  constructor(
    keyword = '',
    pageNum = 0,
    pageSize = 10,
    sortField = 'created_at',
    sortDirection = 'desc'
  ) {
    this.keyword = keyword
    this.pageNum = pageNum
    this.pageSize = pageSize
    this.sortField = sortField
    this.sortDirection = sortDirection
  }

  // Convert to query parameters for API call
  toQueryParams() {
    const params = new URLSearchParams()
    
    params.append('keyword', this.keyword)
    params.append('pageNum', this.pageNum.toString())
    params.append('pageSize', this.pageSize.toString())
    params.append('sortField', this.sortField)
    params.append('sortDirection', this.sortDirection)
    
    return params.toString()
  }

  // Create a new instance with updated parameters
  withKeyword(keyword) {
    return new GetAllUsersRequest(keyword, this.pageNum, this.pageSize, this.sortField, this.sortDirection)
  }

  withPage(pageNum) {
    return new GetAllUsersRequest(this.keyword, pageNum, this.pageSize, this.sortField, this.sortDirection)
  }

  withPageSize(pageSize) {
    return new GetAllUsersRequest(this.keyword, this.pageNum, pageSize, this.sortField, this.sortDirection)
  }

  withSort(sortField, sortDirection) {
    return new GetAllUsersRequest(this.keyword, this.pageNum, this.pageSize, sortField, sortDirection)
  }
}
