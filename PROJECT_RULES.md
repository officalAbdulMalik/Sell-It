
## General Instructions

* Follow existing codebase patterns strictly.
* Do not create duplicate utilities, styles, or constants.
* Always reuse existing architecture, widgets, and helpers.
* Generate production-ready, scalable Flutter code only.

---

## Architecture (BLoC + Clean Architecture)

* Use Clean Architecture with BLoC.

* flutter_bloc is mandatory.

* Separation:

  * Presentation (UI)
  * Domain (business logic)
  * Data (API / repositories)

* Business logic must NEVER be in UI.

* UI must only render state.

---

## Project Structure

```text
feature/
├── data/
├── domain/
├── presentation/
│   ├── bloc/
│   ├── screens/
│   └── widgets/
```

---

## Design System (IMPORTANT)

### ALWAYS USE EXISTING DESIGN FILES:

* AppTextStyles
* AppColors
* AppImages
* AppTheme (if available)

### RULES:

* NEVER create new colors manually (e.g. Colors.blue, #FFFFFF).
* NEVER create new TextStyle manually unless not defined.
* NEVER hardcode image paths.
* if not have in existing then you can create but you should tell me
* ALWAYS use:

  * AppColors.*
  * AppTextStyles.*
  * AppImages.*

### Example:

```dart id="k1x9pz"
Text(
  "Hello",
  style: AppTextStyles.heading,
);

Container(
  color: AppColors.primary,
);

Image.asset(AppImages.logo);
```

---

## Responsive Design

* Use flutter_screenutil only.

* Allowed:

  * .w
  * .h
  * .sp
  * .r

* Hardcoded values are NOT allowed except rare cases.

---

## Pixel Perfect UI

* Match Figma exactly.
* Follow spacing, typography, and layout strictly.
* Do not guess UI values.
* Always reuse design system tokens.

---

## State Management (BLoC)

### Rules:

* Each feature must have:

  * Event
  * State
  * Bloc

### States:

* Initial
* Loading
* Success
* Error

### UI Handling:

* BlocBuilder → UI
* BlocListener → side effects
* BlocConsumer → both

### Performance:

* Use Equatable for events/states.
* Use buildWhen to prevent unnecessary rebuilds.

---

## API Handling

* Use Http package (or existing networking layer).
* Use Repository Pattern.
* All API calls must go through repository.
* Never call API directly in UI or Bloc.
* Handle all exceptions properly.

### Error Handling:

* Show snackbar for errors.
* Use server message if available.
* Use fallback message if null.

---

## Loading States

### GET APIs:

* Use shimmer loading.

### POST / UPDATE / DELETE:

* Use button loader (three-dot animation or inline loader).
* Disable button while loading.

---

## Images

* Use CachedNetworkImage for network images.
* Use AppImages for assets.
* Always include:

  * placeholder
  * error widget

---

## Performance Rules

* Use const constructors whenever possible.
* Avoid unnecessary rebuilds.
* Use buildWhen in BLoC.
* Break large widgets into smaller components.
* Avoid deep widget nesting.

---

## Navigation

* Use existing navigation system only.
* Do not introduce new navigation libraries.
* Pass only required arguments.

---

## Naming Conventions

### Widgets:

* LoginScreen
* ProductCard

### Files:

* login_screen.dart
* product_card.dart

### Bloc:

* login_bloc.dart
* login_event.dart
* login_state.dart

---

## Code Generation Rules (IMPORTANT)

Whenever generating code:

1. Always follow Clean Architecture.
2. Always use BLoC pattern.
3. Always use ScreenUtil.
4. Always use AppColors / AppTextStyles / AppImages.
5. Never create duplicate utilities.
6. Add shimmer for GET APIs.
7. Add loader for POST APIs.
8. Handle API errors properly.
9. Optimize performance.
10. Match Figma exactly.
11. Reuse existing code first before creating new code.
12. Generate only required files.
