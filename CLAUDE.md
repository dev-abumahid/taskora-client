# CLAUDE.md

## 1. Project Stack

- React.js + TypeScript
- React Router (Data Mode)
- Redux Toolkit + RTK Query
- Tailwind CSS + shadcn/ui
- React Hook Form

## 2. Architecture & Code Organization

- Follow a feature-based folder structure.
- Never write an entire page or feature in a single file.
- Split UI into small, reusable components.
- Keep components focused on a single responsibility.
- Separate pages, components, hooks, services, types, and utilities.
- Keep business logic outside UI components whenever possible.
- Avoid unnecessary abstractions and over-engineering.
- Use shared components for repeated UI patterns.

## 3. Component Rules

- Use functional components with TypeScript.
- Define proper Props interfaces/types.
- Avoid `any`; use strict TypeScript types.
- Keep components clean, readable, and small.
- Reuse existing components before creating new ones.
- Use named exports consistently.
- Avoid duplicate code and unnecessary state.

## 4. API & State Management

- **MUST use RTK Query for all API calls.**
- Never use fetch or Axios directly inside components.
- Define API endpoints using RTK Query API slices.
- Keep API logic separate from UI.
- Use Redux Toolkit for global application state.
- Use local state for component-specific UI state.
- Avoid duplicating server data in Redux slices.
- Handle loading, error, empty, and success states.
- Use proper cache tags and invalidation.

## 5. Forms & Validation

- **MUST use React Hook Form for every form.**
- Never manage form fields manually with useState.
- Use `register`, `Controller`, `handleSubmit`, and `formState` appropriately.
- Do not introduce Zod, Yup, or other validation libraries.
- Use native HTML validation when necessary.
- Create reusable form fields when patterns repeat.
- Handle submission errors and loading states properly.

## 6. UI & Styling

- Use shadcn/ui as the primary UI component library.
- Use Tailwind CSS for styling.
- Never hardcode colors (hex, RGB, named colors).
- Use semantic theme tokens and CSS variables.
- Maintain consistent typography, spacing, radius, shadows, and colors.
- Support both light and dark themes.
- Never create duplicate UI components when an existing component can be reused.
- Avoid unnecessary inline styles.

## 7. Responsive Design

- Every page and component MUST be responsive.
- Follow a mobile-first approach.
- Support mobile, tablet, laptop, and desktop screens.
- Avoid fixed widths/heights unless necessary.
- Use responsive Tailwind breakpoints.
- Prevent horizontal overflow and broken layouts.
- Ensure dialogs, tables, forms, and navigation work on mobile.

## 8. Routing

- Follow React Router Data Mode conventions.
- Use loaders and actions where appropriate.
- Keep route definitions organized.
- Use nested layouts for shared page structures.
- Implement proper protected routes and error boundaries.
- Avoid unnecessary navigation logic inside components.

## 9. Code Quality

- Write clean, readable, maintainable code.
- Follow consistent naming conventions.
- Avoid unnecessary dependencies.
- Avoid premature optimization.
- Use memoization only when it provides measurable benefits.
- Remove unused imports, variables, and dead code.
- Keep accessibility in mind (semantic HTML, labels, keyboard navigation).
- Never ignore TypeScript errors.

## 10. Development Workflow

Before implementing any feature:

1. Inspect the existing project structure and conventions.
2. Reuse existing components, hooks, utilities, and patterns.
3. Break complex features into smaller components.
4. Keep implementation consistent with existing architecture.
5. Verify responsive behavior and theme consistency.
6. Check TypeScript errors and build status.

## Golden Rules

- Consistency over creativity.
- Reusability over duplication.
- Components over giant files.
- RTK Query for every API request.
- React Hook Form for every form.
- Theme tokens over hardcoded colors.
- Mobile-first responsive design.
- Never change existing architecture without a good reason.
- Do not introduce new libraries without explicit approval.

**Always follow these rules for every new feature and modification.**
