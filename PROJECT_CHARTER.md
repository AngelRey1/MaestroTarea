# Smart Task Manager - Project Charter

## Project Overview

**What We're Building**: A Smart Task Manager app that demonstrates real-world mobile development patterns with HTTP requests. The app allows users to create new tasks (POST) and retrieve task details (GET), mirroring common scenarios like user registration followed by profile retrieval.

**Start Date**: October 28, 2025  
**Technology Stack**: Flutter, Dart, Dio (HTTP client), Riverpod (State management), Freezed (Code generation)

---

## Learning Goals

### Primary Objectives

1. **Master HTTP Request Lifecycle**
   - Understand the complete journey from UI interaction to server response
   - Learn when and how to use POST vs GET requests
   - Handle different HTTP status codes appropriately

2. **Implement Clean Architecture**
   - Separate concerns using feature-first architecture
   - Understand the flow: Presentation → Domain → Data layers
   - Learn why separation of layers matters for maintainability and testing

3. **Error Handling Best Practices**
   - Convert technical errors into user-friendly messages
   - Handle network timeouts, connection errors, and server errors
   - Implement retry mechanisms and loading states

4. **State Management with Riverpod**
   - Manage application state reactively
   - Understand providers and state notifiers
   - Learn dependency injection patterns

5. **Modern UI/UX Design**
   - Apply Gen Z aesthetic principles (glassmorphism, generous spacing)
   - Implement smooth loading states and animations
   - Create intuitive user feedback mechanisms

### Secondary Objectives

- Practice using code generation tools (Freezed, JSON Serializable)
- Understand dependency injection and inversion of control
- Learn to structure scalable Flutter projects
- Develop debugging skills for network-related issues

---

## Architectural Decisions

### 1. Feature-First Architecture

**Decision**: Organize code by features (tasks/) rather than layers (models/, views/, controllers/)

**Rationale**: 
- Related code stays together, making it easier to understand and modify
- When working on the "tasks" feature, all relevant files are in one place
- Easier to remove or add features without affecting the entire codebase
- Analogy: Like organizing a kitchen by cooking stations (pasta station, baking station) rather than by item type (all plates together, all pots together)

### 2. Clean Architecture Layers

**Layers**:
```
features/tasks/
├── domain/        # Business logic (what is a task, what operations can we perform)
├── data/          # How we get/send data (API calls, models, repositories)
└── presentation/  # What users see (UI, widgets, state management)
```

**Rationale**:
- **Domain layer** is independent - it doesn't know about UI or APIs
- **Data layer** can be swapped (switch from JSONPlaceholder to real API) without changing business logic
- **Presentation layer** focuses only on displaying data and handling user interaction
- Testing becomes easier - each layer can be tested independently

### 3. Repository Pattern

**Decision**: Use repositories as intermediaries between data sources and use cases

**Rationale**:
- Abstracts data source details (the UI doesn't care if data comes from API or cache)
- Easy to mock for testing
- Can combine multiple data sources (API + local database)
- Analogy: Like a librarian - you ask for a book, you don't care which shelf it comes from

### 4. Dio for HTTP Requests

**Decision**: Use Dio instead of Flutter's built-in http package

**Rationale**:
- Interceptors for centralized logging and error handling
- Built-in support for timeouts, retries, and request cancellation
- Better error handling with typed exceptions
- More feature-rich for production apps

### 5. Riverpod for State Management

**Decision**: Use Riverpod over Bloc (which Very Good CLI provides by default)

**Rationale**:
- Simpler boilerplate for this project's scope
- Compile-time safety (catches errors during development)
- Excellent for dependency injection
- Modern alternative that's gaining industry adoption

### 6. Freezed for Models

**Decision**: Use Freezed for immutable data classes

**Rationale**:
- Automatic generation of copyWith, equality, toString methods
- Guarantees immutability (safer, fewer bugs)
- Works seamlessly with JSON serialization
- Less boilerplate code to write and maintain

---

## Project Structure

```
lib/
├── core/                      # Shared utilities across features
│   ├── network/
│   │   ├── dio_client.dart           # HTTP client configuration
│   │   └── network_exceptions.dart   # Custom error handling
│   └── constants/
│       └── api_constants.dart        # API URLs and timeouts
│
├── features/
│   └── tasks/                 # Everything related to tasks
│       ├── data/
│       │   ├── models/              # JSON serializable models
│       │   ├── datasources/         # API calls
│       │   └── repositories/        # Implementation of repositories
│       ├── domain/
│       │   ├── entities/            # Pure Dart objects (business logic)
│       │   ├── repositories/        # Repository interfaces
│       │   └── usecases/            # Business operations
│       └── presentation/
│           ├── pages/               # Full screens
│           ├── widgets/             # Reusable UI components
│           └── providers/           # State management
│
└── main.dart
```

---

## API Integration Strategy

### Using JSONPlaceholder

**Base URL**: `https://jsonplaceholder.typicode.com`

**Why JSONPlaceholder?**
- Free fake REST API perfect for learning
- No authentication required
- Realistic responses without backend setup
- Returns predictable data structures

### Endpoints Used

| Method | Endpoint | Purpose | Request Body | Response |
|--------|----------|---------|--------------|----------|
| POST | `/posts` | Create task | `{title, body, userId}` | Task with generated `id` |
| GET | `/posts/{id}` | Get task details | None | Single task object |
| GET | `/posts` | Get all tasks | None | Array of tasks |

### Mapping Strategy

JSONPlaceholder uses `posts` and `body`, but our domain uses `tasks` and `description`:
- API endpoint: `/posts` → Our feature: `tasks`
- API field: `body` → Our field: `description` (mapped with `@JsonKey(name: 'body')`)

---

## Error Handling Strategy

### Error Types and User Messages

| Technical Error | User-Friendly Message | When It Happens |
|----------------|----------------------|-----------------|
| Connection Timeout | "Request taking too long. Try again?" | Server doesn't respond in time |
| No Internet | "You're offline. Check your connection." | Device has no internet |
| 404 Not Found | "Oops! We couldn't find that." | Wrong endpoint or deleted resource |
| 500 Server Error | "Something went wrong on our end." | Backend issues |
| 400 Bad Request | "Invalid request. Please check your input." | Malformed data sent |

### Error Handling Philosophy

- **Never show technical jargon to users** (no stack traces, no DioException messages)
- **Provide actionable feedback** ("Check your connection" not "Network error")
- **Use emojis sparingly** (✅ ❌) to quickly convey success/failure
- **Always offer a way forward** (Retry button, clear instructions)

---

## Development Milestones

- [x] Phase 1: Project Setup (Very Good CLI, dependencies, git)
- [x] Phase 2: Core Network Layer (DioClient, error handling)
- [x] Phase 3: Domain Layer (entities, repositories, use cases)
- [x] Phase 4: Data Layer (models, data sources, repository implementation)
- [x] Phase 5: Presentation Layer (providers, pages, widgets)
- [x] Phase 6: Integration & Testing
- [ ] Phase 7: Documentation & Reflection

---

## Testing Strategy

### Unit Tests
- Test use cases in isolation
- Mock repositories to test business logic
- Verify error handling paths

### Widget Tests
- Test UI components render correctly
- Verify form validation
- Test loading and error states

### Integration Tests
- Test complete flows (create task → view details)
- Test with real API calls to JSONPlaceholder
- Verify state management updates UI correctly

---

## Success Metrics

### Technical Metrics
- [ ] All HTTP requests have proper error handling
- [ ] Loading states shown during all async operations
- [ ] User can create task and immediately view details
- [ ] App handles offline scenarios gracefully
- [ ] Code follows Clean Architecture principles

### Learning Metrics
- [ ] Can explain the journey of data from UI to API and back
- [ ] Understand when to use POST vs GET
- [ ] Can add a new feature following the established architecture
- [ ] Can debug network errors independently
- [ ] Comfortable with Riverpod state management

### User Experience Metrics
- [ ] No technical jargon in error messages
- [ ] UI feels responsive (loading indicators, smooth transitions)
- [ ] User always knows what's happening (feedback on every action)
- [ ] App doesn't crash on network errors

---

## Proactive AI Usage Strategy

### ❌ Reactive Approach (Avoid)
"Give me code for X"
"Fix this error"
"How do I do Y"

### ✅ Proactive Approach (Use)
"I'm implementing X. I've already done Y. Can you explain why Z pattern is used and what edge cases I should consider?"

"Review this error handling. Are there scenarios I'm missing? Is this message clear for university students?"

"I'm getting this error [paste code and error]. Here's my setup [paste relevant code]. What could cause this?"

### Golden Rule
**Ask "why" and "where," not just "what"**

Use AI as a mentor who helps you understand concepts, not a code generator that you blindly copy from.

---

## Risk Assessment

### Technical Risks

| Risk | Impact | Mitigation |
|------|--------|------------|
| JSONPlaceholder unavailable | High | Add error handling for network failures, consider fallback mock data |
| API rate limiting | Medium | Implement caching, throttle requests |
| Breaking changes in dependencies | Medium | Lock dependency versions, test before updating |

### Learning Risks

| Risk | Impact | Mitigation |
|------|--------|------------|
| Copy-paste without understanding | High | Document each architectural decision, ask "why" before implementing |
| Overwhelming complexity | Medium | Break down into small milestones, complete one layer at a time |
| Getting stuck on errors | Medium | Use proactive AI prompting, refer to official documentation |

---

## Resources and References

### Official Documentation
- [Flutter HTTP Guide](https://docs.flutter.dev/cookbook/networking/fetch-data)
- [Dio Documentation](https://pub.dev/packages/dio)
- [Riverpod Documentation](https://riverpod.dev/)
- [Freezed Documentation](https://pub.dev/packages/freezed)

### API Reference
- [JSONPlaceholder Guide](https://jsonplaceholder.typicode.com/guide/)

### Architecture Resources
- [Flutter Clean Architecture](https://resocoder.com/flutter-clean-architecture-tdd/)
- [Feature-First Organization](https://codewithandrea.com/articles/flutter-project-structure/)

---

## Reflection Questions (To Answer After Completion)

### Technical Understanding
1. Why do we separate data sources, repositories, and entities?
2. What happens if you remove the try-catch block from your repository? 
3. Why use interceptors instead of logging directly in each API call?

### Problem-Solving
4. If a POST request succeeds but the server returns a 200 status with an error message in the body, how would you handle it?
5. Describe the journey of user data from tapping "Create Task" to seeing the success message.

### AI Tool Usage
6. Describe one instance where Gemini/AI helped you understand a concept better than Google.
7. What prompt resulted in the most helpful AI response? Why was it effective?

### Confidence Assessment (Rate 1-5)
8. How confident are you in creating a new POST endpoint without AI assistance?
9. How confident are you in debugging a network error?
10. How confident are you in explaining this architecture to a teammate?

---

## Next Steps After Completion

### Extension Challenges
1. **Add DELETE functionality**: Remove a task
2. **Implement PUT**: Update an existing task
3. **Add local caching**: Store tasks offline using Hive or Isar
4. **Retry logic**: Automatically retry failed requests
5. **Pagination**: Load tasks in batches of 10
6. **Search functionality**: Filter tasks by title

### Production Readiness
- Add comprehensive unit and widget tests
- Implement proper logging (not just print statements)
- Add analytics to track user behavior
- Implement proper authentication
- Set up CI/CD pipeline

---

## Team Communication

**Solo Developer**: This is your guide and accountability document. Review it regularly.

**With Team**: Share this charter so everyone understands:
- Why we structured the project this way
- What patterns we're following
- How to add new features consistently

---

**Last Updated**: October 28, 2025  
**Project Status**: ✅ Implementation Complete - Ready for Testing & Reflection
