# Admin Components Structure

This directory contains all the components for the admin management interface, organized for easy maintenance and scalability.

## Folder Structure

```
src/components/admin/
├── README.md                    # This documentation file
├── AdminHeader.vue             # Header component with logo, notifications, and user menu
├── AdminSidebar.vue            # Desktop sidebar navigation
├── AdminMobileSidebar.vue      # Mobile sidebar overlay
├── AdminBreadcrumb.vue         # Breadcrumb navigation component
└── tabs/                       # Tab content components
    ├── SystemOverview.vue      # Dashboard with stats and recent activity
    ├── UserManagement.vue      # User management table and actions
    ├── CourseManagement.vue    # Course management grid view
    └── ExamManagement.vue      # Exam management table view
```

## Component Descriptions

### Core Components

- **AdminHeader.vue**: Contains the main header with logo, mobile menu button, notifications, and user dropdown menu
- **AdminSidebar.vue**: Desktop sidebar with tab navigation and icons
- **AdminMobileSidebar.vue**: Mobile-responsive sidebar overlay with the same navigation
- **AdminBreadcrumb.vue**: Breadcrumb navigation showing current location

### Tab Components

- **SystemOverview.vue**: Dashboard view with statistics cards and recent activity feed
- **UserManagement.vue**: User management interface with search, table, and CRUD actions
- **CourseManagement.vue**: Course management with card-based layout and status indicators
- **ExamManagement.vue**: Exam management with table view and action buttons

## Data Management

The admin components use a centralized store (`src/stores/adminStore.js`) that provides:

- Tab configuration
- Mock data for all sections
- State management for active tab and mobile menu
- Actions for tab switching and menu toggling

## Usage

```vue
<template>
  <div class="min-h-screen bg-gray-50">
    <AdminHeader @toggleMobileMenu="adminStore.toggleMobileMenu" />
    
    <div class="flex">
      <AdminSidebar 
        :activeTab="adminStore.activeTab" 
        :tabs="adminStore.tabs" 
        @tabChange="adminStore.setActiveTab" 
      />
      
      <AdminMobileSidebar 
        :showMobileMenu="adminStore.showMobileMenu"
        :activeTab="adminStore.activeTab"
        :tabs="adminStore.tabs"
        @closeMobileMenu="adminStore.closeMobileMenu"
        @tabChange="adminStore.setActiveTab"
      />
      
      <main class="flex-1 p-4 md:p-8">
        <AdminBreadcrumb 
          :activeTab="adminStore.activeTab" 
          :tabs="adminStore.tabs" 
        />
        
        <SystemOverview v-if="adminStore.activeTab === 'overview'" :recentActivities="adminStore.recentActivities" />
        <UserManagement v-if="adminStore.activeTab === 'users'" :users="adminStore.users" />
        <CourseManagement v-if="adminStore.activeTab === 'courses'" :courses="adminStore.courses" />
        <ExamManagement v-if="adminStore.activeTab === 'exams'" :exams="adminStore.exams" />
      </main>
    </div>
  </div>
</template>
```

## Benefits of This Structure

1. **Modularity**: Each component has a single responsibility
2. **Reusability**: Components can be easily reused or modified
3. **Maintainability**: Easy to locate and update specific functionality
4. **Scalability**: New tabs or features can be added without affecting existing code
5. **Testing**: Each component can be tested independently
6. **Performance**: Components are loaded only when needed

## Adding New Features

To add a new admin section:

1. Create a new component in the `tabs/` directory
2. Add the tab configuration to `adminStore.js`
3. Import and use the component in the main Admin.vue file
4. Add any necessary data to the store

## Styling

All components use Tailwind CSS classes and follow the existing design system with:
- Teal color scheme (`teal-500`, `teal-600`, etc.)
- Consistent spacing and typography
- Responsive design patterns
- Consistent border radius and shadows
