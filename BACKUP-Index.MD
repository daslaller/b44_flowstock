# RepairX — Source Backup Index

> Backup generated 2026-07-05. The project can be recreated from the `.md` files alone:
> `BACKUP-Source-1-Pages.md`, `BACKUP-Source-2a-Components.md`, `BACKUP-Source-2b-Components.md`, `BACKUP-Source-2c-Dashboard.md`, `BACKUP-Source-3-Core.md`,
> plus the root-config appendix at the end of this file.

---

## 1. Legend / Decisions

| Bucket | Treatment | What it means |
|---|---|---|
| **Verbatim** | Copied byte-for-byte into a fenced block under a `# #relative/path.ext` heading in `BACKUP-Source-*.md`. | All custom / app-specific code. Recreate by writing each block back to its path. |
| **Boiled down** | Listed below with a descriptor (exports, variants, sizes, props/defaults, key classes, non-stock customization). | Standard UI-primitive libraries (shadcn/ui, Radix wrappers) and reproducible platform boilerplate (utils, auth context, route guards, query-client, entry point, app-params, SDK client init). Rebuild from the descriptor; if "stock", regenerate via `npx shadcn@latest add <name>`. |
| **Ignored** | Not included. | Docs / READMEs / config-only files with no logic (`README.md`, `eslint.config.js`, `.gitignore`). |

### Conventions
- Paths in headings are relative to the project root (`# #src/pages/Dashboard.jsx`).
- Code fences use the correct language tag: ` ```jsx `, ` ```js `, ` ```ts `, ` ```css `, ` ```html `, ` ```jsonc `.
- `@/` is the path alias for `./src/` (see `jsconfig.json`).
- Entity schemas live in `base44/entities/*.jsonc` (not in `src/`) and are **not** part of this source backup; they are platform-managed. The app reads them via `@/entities/all` (a Base44 Vite plugin virtual module).
- Dependencies are listed in `package.json` (appendix). Key runtime deps: `react`, `react-router-dom`, `@tanstack/react-query`, `@hello-pangea/dnd`, `date-fns`, `lucide-react`, `recharts`, `@base44/sdk`, `@base44/vite-plugin`, `tailwindcss`, `tailwindcss-animate`, `class-variance-authority`, `clsx`, `tailwind-merge`, `react-hook-form`, `zod`, `sonner`, `next-themes`.

---

## 2. Verbatim File Index

### Pages (`src/pages/`)
| Path | Role |
|---|---|
| `src/pages/Dashboard.jsx` | Dashboard: Quick Intake bar (AI parse → /repair/new), 4 metric cards, recent repairs list (opens repair modal), job-pipeline + low-stock side cards. |
| `src/pages/Kanban.jsx` | Repair board: 6 drag-and-drop columns (@hello-pangea/dnd), optimistic status update, "New Repair Job" modal, card click opens repair modal, refreshes on modal edits. |
| `src/pages/Inventory.jsx` | Inventory page: type-filter tabs (all/part/service/repair), search, grid/list toggle, opens ItemForm in a centered Dialog modal. |
| `src/pages/Onboarding.jsx` | Shown when user has no company: Create Company (super_admin) or Join Company (pending technician) via 6-char join code. |
| `src/pages/RepairIntake.jsx` | 3-step AI intake wizard: raw text → AI parse/review (inline-editable ParsedFields) → details → creates Customer/Asset/RepairJob then opens repair modal. |
| `src/pages/PurchaseOrders.jsx` | PO list: status summary chips, search, table, opens POFormModal. |
| `src/pages/CannedMessages.jsx` | Canned templates: variable reference card, list, create/edit modal using VariableTextarea with `{{ }}` autocomplete. |
| `src/pages/CustomerPurchases.jsx` | Trade-in list: status chips, lost-goods chip, search, table, opens PurchaseFormModal. |
| `src/pages/Settings.jsx` | Settings shell rendering SupplierManager. |

### Components (`src/components/`)
| Path | Role |
|---|---|
| `src/components/InlineEditField.jsx` | Reusable inline-edit span (text/number/date/multiline); click to edit, Enter/blur commit, Esc cancel. |
| `src/components/VariableTextarea.jsx` | Textarea with `{{ }}` context-variable autocomplete dropdown (arrow keys + Enter/Tab insert, Esc close). |
| `src/components/UserNotRegisteredError.jsx` | Full-screen "Access Restricted" error screen. |
| `src/components/kanban/KanbanColumn.jsx` | Droppable column with header/count, skeletons, "Add card" footer. |
| `src/components/kanban/KanbanCard.jsx` | Draggable card: priority left-border, device tag, line-item count, assignee avatar, hover-delete. |
| `src/components/kanban/RepairJobFormModal.jsx` | "New Repair Job" Dialog form (title, customer, device, status, priority, assignee, notes). |
| `src/components/inventory/InventoryList.jsx` | Grid of ItemCards with type/category badges, stock badge, Serials + Edit buttons; opens SerialNumberManager dialog for parts. |
| `src/components/inventory/ItemForm.jsx` | Tripartite item form: Part (always serialized, serial_mode auto/manual, auto-generate serials), Service (no stock), Repair bundle (linked Part+Service, AI price-split with unit-cost fallback). |
| `src/components/inventory/SerialNumberManager.jsx` | Add single serial (manual) or auto-generate N serials from SKU; delete serial; auto-adjusts item stock. |
| `src/components/repair/RepairDetailModal.jsx` | Full ticket detail in a large Dialog: inline-editable title/status/priority/scheduling/customer/device/serial/issue/notes, auto-notify toggle, JobLineItems, JobComments. |
| `src/components/repair/JobLineItems.jsx` | Add parts/services to a job (search + select + qty); shows repair part/service price split; persists to RepairJob.line_items. |
| `src/components/repair/JobComments.jsx` | Comment thread with @user / #inventory mention dropdown, `{{ }}` variable autocomplete (VariableTextarea), ⌘+Enter send, tagged inventory chips. |
| `src/components/po/POFormModal.jsx` | PO create/edit Dialog: AI invoice upload+parse, details/line-items/receive-result tabs, "Mark as Received" (stock update + auto customer email via parts_arrived canned template). |
| `src/components/po/POStatusBadge.jsx` | PO status badge with 6 statuses. |
| `src/components/po/POLineItemsEditor.jsx` | PO line-item rows: name/SKU/linked-inventory/qty/unit-cost, auto total, "new item on receive" warning. |
| `src/components/purchase/PurchaseFormModal.jsx` | Trade-in create/edit Dialog: AI assessment (always >0€; 0€ = manual lost-goods), offer/lost-goods logic, status flow pills, resolution+resale on resolved. |
| `src/components/purchase/PurchaseStatusBadge.jsx` | Trade-in status badge + exported `PURCHASE_STATUS_CONFIG`. |
| `src/components/settings/SupplierManager.jsx` | Supplier CRUD card + Dialog (name, contact, phone, email, website, address, notes, active). |
| `src/components/dashboard/LowStockAlert.jsx` | Low-stock card (legacy/unused by current Dashboard). |
| `src/components/dashboard/RecentActivity.jsx` | Combined repair+PO activity feed (legacy/unused). |
| `src/components/dashboard/QuickActions.jsx` | Quick action buttons (legacy/unused). |
| `src/components/dashboard/MetricCard.jsx` | Trend metric card (legacy/unused; Dashboard defines its own local MetricCard). |
| `src/components/dashboard/RepairJobOverview.jsx` | Repair status overview (legacy/unused; uses backlog/todo statuses). |

### Core (`src/`)
| Path | Role |
|---|---|
| `src/App.jsx` | Root: AuthProvider → QueryClientProvider → Router → AuthenticatedApp (auth gate) → CompanyProvider → RepairModalProvider → Layout + Routes. |
| `src/Layout.jsx` | App shell: dark sidebar (nav items + company chip + sign out), mobile header, `<main>{children}</main>`. |
| `src/context/CompanyContext.jsx` | Multi-tenant context: loads user + active UserCompany memberships, auto-selects saved company (localStorage `repairx_active_company`), switchCompany/refreshCompanies. |
| `src/context/RepairModalContext.jsx` | Global repair-ticket modal: `openRepair(job)`, `closeRepair()`, `refreshTick` (bump to refresh lists). |

---

## 3. Boiled-Down Boilerplate Descriptors

### `src/components/ui/*` — shadcn/ui (stock)
All UI primitives are **stock shadcn/ui**, `new-york` style, JSX (not TSX), `neutral` baseColor, `cssVariables: true`, no prefix, `lucide` icons (see `components.json`). **No customizations** in any of them. Regenerate with `npx shadcn@latest add <name>`. File-by-file exports:

| File | Exports |
|---|---|
| `accordion.jsx` | `Accordion, AccordionItem, AccordionTrigger, AccordionContent` (Radix accordion; ChevronDown icon; animate-accordion-up/down keyframes defined in tailwind.config.js). |
| `alert.jsx` | `Alert, AlertTitle, AlertDescription` (cva variants: default, destructive). |
| `alert-dialog.jsx` | `AlertDialog, AlertDialogPortal, AlertDialogOverlay, AlertDialogTrigger, AlertDialogContent, AlertDialogHeader, AlertDialogFooter, AlertDialogTitle, AlertDialogDescription, AlertDialogAction, AlertDialogCancel` (Action uses `buttonVariants()`, Cancel uses `buttonVariants({variant:"outline"})`). |
| `aspect-ratio.jsx` | `AspectRatio` (Radix root only). |
| `avatar.jsx` | `Avatar, AvatarImage, AvatarFallback` (10×10 rounded-full). |
| `badge.jsx` | `Badge, badgeVariants` (cva variants: default, secondary, destructive, outline). |
| `button.jsx` | `Button, buttonVariants` (cva; variants: default, destructive, outline, secondary, ghost, link; sizes: default h-9, sm h-8, lg h-10, icon h-9 w-9; uses `@radix-ui/react-slot` asChild). |
| `calendar.jsx` | `Calendar` (react-day-picker; uses buttonVariants for nav/day; ChevronLeft/Right). |
| `carousel.jsx` | `Carousel, CarouselContent, CarouselItem, CarouselPrevious, CarouselNext` (embla-carousel-react; context + useCarousel). |
| `chart.jsx` | `ChartContainer, ChartTooltip, ChartTooltipContent, ChartLegend, ChartLegendContent, ChartStyle` (recharts wrapper; context + useChart; getPayloadConfigFromPayload helper). |
| `checkbox.jsx` | `Checkbox` (Radix; Check icon; 4×4). |
| `collapsible.jsx` | `Collapsible, CollapsibleTrigger, CollapsibleContent` (Radix re-exports). |
| `command.jsx` | `Command, CommandDialog, CommandInput, CommandList, CommandEmpty, CommandGroup, CommandItem, CommandShortcut, CommandSeparator` (cmdk; CommandDialog wraps Dialog). |
| `context-menu.jsx` | full Radix context-menu set (`ContextMenu, Trigger, Content, Item, CheckboxItem, RadioItem, Label, Separator, Shortcut, Group, Portal, Sub, SubContent, SubTrigger, RadioGroup`). |
| `dialog.jsx` | `Dialog, DialogPortal, DialogOverlay, DialogTrigger, DialogClose, DialogContent, DialogHeader, DialogFooter, DialogTitle, DialogDescription` (Radix dialog; max-w-lg default; built-in X close button). |
| `drawer.jsx` | `Drawer, DrawerPortal, DrawerOverlay, DrawerTrigger, DrawerClose, DrawerContent, DrawerHeader, DrawerFooter, DrawerTitle, DrawerDescription` (vaul). |
| `dropdown-menu.jsx` | full Radix dropdown-menu set (`DropdownMenu, Trigger, Content, Item, CheckboxItem, RadioItem, Label, Separator, Shortcut, Group, Portal, Sub, SubContent, SubTrigger, RadioGroup`; sideOffset=4). |
| `form.jsx` | `useFormField, Form, FormItem, FormLabel, FormControl, FormDescription, FormMessage, FormField` (react-hook-form integration). |
| `hover-card.jsx` | `HoverCard, HoverCardTrigger, HoverCardContent` (align=center, sideOffset=4). |
| `input.jsx` | `Input` (forwardRef text input; h-9; standard shadcn classes). |
| `input-otp.jsx` | `InputOTP, InputOTPGroup, InputOTPSlot, InputOTPSeparator` (input-otp; Minus separator). |
| `label.jsx` | `Label` (Radix label; cva `text-sm font-medium leading-none`). |
| `menubar.jsx` | full Radix menubar set. |
| `navigation-menu.jsx` | `navigationMenuTriggerStyle, NavigationMenu, NavigationMenuList, NavigationMenuItem, NavigationMenuContent, NavigationMenuTrigger, NavigationMenuLink, NavigationMenuIndicator, NavigationMenuViewport` (cva trigger style). |
| `pagination.jsx` | `Pagination, PaginationContent, PaginationLink, PaginationItem, PaginationPrevious, PaginationNext, PaginationEllipsis` (uses buttonVariants). |
| `popover.jsx` | `Popover, PopoverTrigger, PopoverContent, PopoverAnchor` (w-72, align=center, sideOffset=4). |
| `progress.jsx` | `Progress` (Radix; translateX indicator). |
| `radio-group.jsx` | `RadioGroup, RadioGroupItem` (Radix; Circle indicator). |
| `resizable.jsx` | `ResizablePanelGroup, ResizablePanel, ResizableHandle` (react-resizable-panels; GripVertical handle). |
| `scroll-area.jsx` | `ScrollArea, ScrollBar` (Radix; orientation default vertical). |
| `select.jsx` | `Select, SelectGroup, SelectValue, SelectTrigger, SelectContent, SelectLabel, SelectItem, SelectSeparator, SelectScrollUpButton, SelectScrollDownButton` (Radix; position="popper"). |
| `separator.jsx` | `Separator` (Radix; orientation default horizontal, decorative). |
| `sheet.jsx` | `Sheet, SheetPortal, SheetOverlay, SheetTrigger, SheetClose, SheetContent, SheetHeader, SheetFooter, SheetTitle, SheetDescription` (Radix dialog; cva side variants top/bottom/left/right default right; built-in X). |
| `sidebar.jsx` | full shadcn sidebar set (`Sidebar, SidebarContent, SidebarFooter, SidebarGroup, SidebarGroupAction, SidebarGroupContent, SidebarGroupLabel, SidebarHeader, SidebarInput, SidebarInset, SidebarMenu, SidebarMenuAction, SidebarMenuBadge, SidebarMenuButton, SidebarMenuItem, SidebarMenuSkeleton, SidebarMenuSub, SidebarMenuSubButton, SidebarMenuSubItem, SidebarProvider, SidebarRail, SidebarSeparator, SidebarTrigger, useSidebar`). **Not used by this app** (Layout.jsx is custom). Stock. |
| `skeleton.jsx` | `Skeleton` (`animate-pulse rounded-md bg-primary/10`). |
| `slider.jsx` | `Slider` (Radix; single thumb). |
| `sonner.jsx` | `Toaster` (sonner; next-themes; group classNames). **Not used** (app uses `@/components/ui/toaster`). Stock. |
| `switch.jsx` | `Switch` (Radix; h-5 w-9; translate-x-4 when checked). |
| `table.jsx` | `Table, TableHeader, TableBody, TableFooter, TableHead, TableRow, TableCell, TableCaption`. |
| `tabs.jsx` | `Tabs, TabsList, TabsTrigger, TabsContent` (Radix; TabsList h-9 bg-muted). |
| `toast.jsx` | `ToastProvider, ToastViewport, Toast, ToastTitle, ToastDescription, ToastClose, ToastAction` (cva variants default/destructive; custom non-Radix viewport). |
| `toaster.jsx` | `Toaster` (renders toasts from `useToast`). |
| `toggle.jsx` | `Toggle, toggleVariants` (cva variants default/outline; sizes default/sm/lg). |
| `toggle-group.jsx` | `ToggleGroup, ToggleGroupItem` (Radix; uses toggleVariants via context). |
| `tooltip.jsx` | `Tooltip, TooltipTrigger, TooltipContent, TooltipProvider` (Radix; bg-primary). |
| `use-toast.jsx` | `useToast, toast` (module-level reducer + listener store; TOAST_LIMIT=20, TOAST_REMOVE_DELAY=1000000). Stock shadcn toast hook. |

### Other boilerplate (boil down)
| File | Descriptor |
|---|---|
| `src/api/base44Client.js` | Stock Base44 SDK init: `export const base44 = createClient({ appId, token, functionsVersion, appBaseUrl, serverUrl:'', requiresAuth:false })` from `@base44/sdk`, using `appParams` from `@/lib/app-params`. |
| `src/lib/app-params.js` | Stock Base44 param resolver: reads `app_id`, `access_token` (removed from URL), `from_url`, `functions_version`, `app_base_url` from URL query → localStorage (`base44_*` snake_case keys); honors `clear_access_token`; env fallbacks `VITE_BASE44_*`. Exports `appParams`. |
| `src/lib/utils.js` | Stock: `export function cn(...inputs){ return twMerge(clsx(inputs)) }` + `export const isIframe = window.self !== window.top`. |
| `src/lib/query-client.js` | Stock: `export const queryClientInstance = new QueryClient({ defaultOptions:{ queries:{ refetchOnWindowFocus:false, retry:1 } } })`. |
| `src/lib/AuthContext.jsx` | Stock Base44 auth context: `AuthProvider` + `useAuth()`. State: user, isAuthenticated, isLoadingAuth, isLoadingPublicSettings, authError, authChecked, appPublicSettings. `checkAppState()` fetches `/api/apps/public/prod/public-settings/by-id/{appId}` via `createAxiosClient` (`@base44/sdk/dist/utils/axios-client`), then `checkUserAuth()` via `base44.auth.me()`. Exposes `logout(shouldRedirect=true)` (`base44.auth.logout`) and `navigateToLogin()` (`base44.auth.redirectToLogin`). Maps 403 reasons `auth_required` / `user_not_registered`. |
| `src/lib/PageNotFound.jsx` | Stock platform 404: uses `useLocation`, react-query to check `base44.auth.me()`, shows 404 + admin note (if admin) + Go Home button. Default export `PageNotFound`. |
| `src/hooks/use-mobile.jsx` | Stock shadcn hook: `useIsMobile()` (breakpoint 768px). |
| `src/utils/index.ts` | `export function createPageUrl(pageName:string){ return '/' + pageName.replace(/ /g,'-'); }` (legacy helper used by unused dashboard components). |
| `src/components/ProtectedRoute.jsx` | Stock route guard (unused by current App.jsx). Uses `useAuth`; `useEffect` calls `checkUserAuth` if not checked; shows fallback spinner while loading; renders `UserNotRegisteredError` for `user_not_registered`, else `unauthenticatedElement` prop or `<Outlet/>`. Default fallback = centered spinner. |

---

## 4. Appendix — Root Config (verbatim, required to render/theme)

The theme cannot be recreated without these. They live outside `src/` (plus `src/index.css` theme tokens and `src/main.jsx` entry, included here because they are theme/render-critical).

### # #index.html
```html
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <link rel="icon" type="image/svg+xml" href="https://base44.com/logo_v2.svg" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link rel="manifest" href="/manifest.json" />
    <title>Base44 APP</title>
  </head>
  <body>
    <div id="root"></div>
    <script type="module" src="/src/main.jsx"></script>
  </body>
</html>
```

### # #tailwind.config.js
```js
/** @type {import('tailwindcss').Config} */
module.exports = {
    darkMode: ["class"],
    content: ["./index.html", "./src/**/*.{ts,tsx,js,jsx}"],
  theme: {
  	extend: {
  		borderRadius: {
  			lg: 'var(--radius)',
  			md: 'calc(var(--radius) - 2px)',
  			sm: 'calc(var(--radius) - 4px)'
  		},
  		colors: {
  			background: 'hsl(var(--background))',
  			foreground: 'hsl(var(--foreground))',
  			card: {
  				DEFAULT: 'hsl(var(--card))',
  				foreground: 'hsl(var(--card-foreground))'
  			},
  			popover: {
  				DEFAULT: 'hsl(var(--popover))',
  				foreground: 'hsl(var(--popover-foreground))'
  			},
  			primary: {
  				DEFAULT: 'hsl(var(--primary))',
  				foreground: 'hsl(var(--primary-foreground))'
  			},
  			secondary: {
  				DEFAULT: 'hsl(var(--secondary))',
  				foreground: 'hsl(var(--secondary-foreground))'
  			},
  			muted: {
  				DEFAULT: 'hsl(var(--muted))',
  				foreground: 'hsl(var(--muted-foreground))'
  			},
  			accent: {
  				DEFAULT: 'hsl(var(--accent))',
  				foreground: 'hsl(var(--accent-foreground))'
  			},
  			destructive: {
  				DEFAULT: 'hsl(var(--destructive))',
  				foreground: 'hsl(var(--destructive-foreground))'
  			},
  			border: 'hsl(var(--border))',
  			input: 'hsl(var(--input))',
  			ring: 'hsl(var(--ring))',
  			chart: {
  				'1': 'hsl(var(--chart-1))',
  				'2': 'hsl(var(--chart-2))',
  				'3': 'hsl(var(--chart-3))',
  				'4': 'hsl(var(--chart-4))',
  				'5': 'hsl(var(--chart-5))'
  			},
  			sidebar: {
  				DEFAULT: 'hsl(var(--sidebar-background))',
  				foreground: 'hsl(var(--sidebar-foreground))',
  				primary: 'hsl(var(--sidebar-primary))',
  				'primary-foreground': 'hsl(var(--sidebar-primary-foreground))',
  				accent: 'hsl(var(--sidebar-accent))',
  				'accent-foreground': 'hsl(var(--sidebar-accent-foreground))',
  				border: 'hsl(var(--sidebar-border))',
  				ring: 'hsl(var(--sidebar-ring))'
  			}
  		},
  		keyframes: {
  			'accordion-down': {
  				from: {
  					height: '0'
  				},
  				to: {
  					height: 'var(--radix-accordion-content-height)'
  				}
  			},
  			'accordion-up': {
  				from: {
  					height: 'var(--radix-accordion-content-height)'
  				},
  				to: {
  					height: '0'
  				}
  			}
  		},
  		animation: {
  			'accordion-down': 'accordion-down 0.2s ease-out',
  			'accordion-up': 'accordion-up 0.2s ease-out'
  		}
  	}
  },
  plugins: [require("tailwindcss-animate")],
}
```

### # #postcss.config.js
```js
export default {
  plugins: {
    tailwindcss: {},
    autoprefixer: {},
  },
}
```

### # #vite.config.js
```js
import base44 from "@base44/vite-plugin"
import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'

// https://vite.dev/config/
export default defineConfig({
  logLevel: 'error', // Suppress warnings, only show errors
  plugins: [
    base44({
      // Support for legacy code that imports the base44 SDK with @/integrations, @/entities, etc.
      // can be removed if the code has been updated to use the new SDK imports from @base44/sdk
      legacySDKImports: process.env.BASE44_LEGACY_SDK_IMPORTS === 'true',
      hmrNotifier: true,
      navigationNotifier: true,
      analyticsTracker: true,
      visualEditAgent: true
    }),
    react(),
  ]
});
```

### # #jsconfig.json
```json
{
  "compilerOptions": {
    "baseUrl": ".",
    "paths": {
      "@/*": ["./src/*"]
    },
    "jsx": "react-jsx",
    "module": "esnext",
    "moduleResolution": "bundler",
    "lib": ["esnext", "dom"],
    "target": "esnext",
    "checkJs": true,
    "skipLibCheck": true,
    "allowSyntheticDefaultImports": true,
    "esModuleInterop": true,
    "resolveJsonModule": true,
    "types": []
  },
  "include": ["src/components/**/*.js", "src/pages/**/*.jsx", "src/Layout.jsx"],
  "exclude": ["node_modules", "dist", "src/vite-plugins", "src/components/ui", "src/api", "src/lib"]
}
```

### # #components.json
```json
{
  "$schema": "https://ui.shadcn.com/schema.json",
  "style": "new-york",
  "rsc": false,
  "tsx": false,
  "tailwind": {
    "config": "tailwind.config.js",
    "css": "src/index.css",
    "baseColor": "neutral",
    "cssVariables": true,
    "prefix": ""
  },
  "aliases": {
    "components": "@/components",
    "utils": "@/lib/utils",
    "ui": "@/components/ui",
    "lib": "@/lib",
    "hooks": "@/hooks"
  },
  "iconLibrary": "lucide"
}
```

### # #package.json
```json
{
  "name": "base44-app",
  "private": true,
  "version": "0.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "lint": "eslint . --quiet",
    "lint:fix": "eslint . --fix",
    "typecheck": "tsc -p ./jsconfig.json",
    "preview": "vite preview"
  },
  "dependencies": {
    "@base44/sdk": "^0.8.35",
    "@base44/vite-plugin": "^1.0.24",
    "@hello-pangea/dnd": "^17.0.0",
    "@hookform/resolvers": "^4.1.2",
    "@radix-ui/react-accordion": "^1.2.3",
    "@radix-ui/react-alert-dialog": "^1.1.6",
    "@radix-ui/react-aspect-ratio": "^1.1.2",
    "@radix-ui/react-avatar": "^1.1.3",
    "@radix-ui/react-checkbox": "^1.1.4",
    "@radix-ui/react-collapsible": "^1.1.3",
    "@radix-ui/react-context-menu": "^2.2.6",
    "@radix-ui/react-dialog": "^1.1.6",
    "@radix-ui/react-dropdown-menu": "^2.1.6",
    "@radix-ui/react-hover-card": "^1.1.6",
    "@radix-ui/react-label": "^2.1.2",
    "@radix-ui/react-menubar": "^1.1.6",
    "@radix-ui/react-navigation-menu": "^1.2.5",
    "@radix-ui/react-popover": "^1.1.6",
    "@radix-ui/react-progress": "^1.1.2",
    "@radix-ui/react-radio-group": "^1.2.3",
    "@radix-ui/react-scroll-area": "^1.2.3",
    "@radix-ui/react-select": "^2.1.6",
    "@radix-ui/react-separator": "^1.1.2",
    "@radix-ui/react-slider": "^1.2.3",
    "@radix-ui/react-slot": "^1.1.2",
    "@radix-ui/react-switch": "^1.1.3",
    "@radix-ui/react-tabs": "^1.1.3",
    "@radix-ui/react-toast": "^1.2.2",
    "@radix-ui/react-toggle": "^1.1.2",
    "@radix-ui/react-toggle-group": "^1.1.2",
    "@radix-ui/react-tooltip": "^1.1.8",
    "@stripe/react-stripe-js": "^3.0.0",
    "@stripe/stripe-js": "^5.2.0",
    "@tanstack/react-query": "^5.84.1",
    "canvas-confetti": "^1.9.4",
    "class-variance-authority": "^0.7.1",
    "clsx": "^2.1.1",
    "cmdk": "^1.0.0",
    "date-fns": "^3.6.0",
    "embla-carousel-react": "^8.5.2",
    "framer-motion": "^11.16.4",
    "html2canvas": "^1.4.1",
    "input-otp": "^1.4.2",
    "jspdf": "^4.2.1",
    "lodash": "^4.17.21",
    "lucide-react": "^0.475.0",
    "moment": "^2.30.1",
    "next-themes": "^0.4.4",
    "react": "^18.2.0",
    "react-day-picker": "^8.10.1",
    "react-dom": "^18.2.0",
    "react-hook-form": "^7.54.2",
    "react-hot-toast": "^2.6.0",
    "react-leaflet": "^4.2.1",
    "react-markdown": "^9.0.1",
    "react-quill": "^2.0.0",
    "react-resizable-panels": "^2.1.7",
    "react-router-dom": "^6.26.0",
    "recharts": "^2.15.4",
    "sonner": "^2.0.1",
    "tailwind-merge": "^3.0.2",
    "tailwindcss-animate": "^1.0.7",
    "three": "^0.171.0",
    "vaul": "^1.1.2",
    "zod": "^3.24.2"
  },
  "devDependencies": {
    "@eslint/js": "^9.19.0",
    "@types/node": "^22.13.5",
    "@types/react": "^18.2.66",
    "@types/react-dom": "^18.2.22",
    "@vitejs/plugin-react": "^4.3.4",
    "autoprefixer": "^10.4.20",
    "baseline-browser-mapping": "^2.8.32",
    "eslint": "^9.19.0",
    "eslint-plugin-react": "^7.37.4",
    "eslint-plugin-react-hooks": "^5.0.0",
    "eslint-plugin-react-refresh": "^0.4.18",
    "eslint-plugin-unused-imports": "^4.3.0",
    "globals": "^15.14.0",
    "postcss": "^8.5.3",
    "tailwindcss": "^3.4.17",
    "typescript": "^5.8.2",
    "vite": "^6.1.0"
  }
}
```

### # #src/main.jsx
```jsx
import React from 'react'
import ReactDOM from 'react-dom/client'
import App from '@/App.jsx'
import '@/index.css'

ReactDOM.createRoot(document.getElementById('root')).render(
  <App />
)
```

### # #src/index.css
```css
@tailwind base;
@tailwind components;
@tailwind utilities;

@layer base {
  :root {
    --background: 0 0% 100%;
    --foreground: 0 0% 3.9%;
    --card: 0 0% 100%;
    --card-foreground: 0 0% 3.9%;
    --popover: 0 0% 100%;
    --popover-foreground: 0 0% 3.9%;
    --primary: 0 0% 9%;
    --primary-foreground: 0 0% 98%;
    --secondary: 0 0% 96.1%;
    --secondary-foreground: 0 0% 9%;
    --muted: 0 0% 96.1%;
    --muted-foreground: 0 0% 45.1%;
    --accent: 0 0% 96.1%;
    --accent-foreground: 0 0% 9%;
    --destructive: 0 84.2% 60.2%;
    --destructive-foreground: 0 0% 98%;
    --border: 0 0% 89.8%;
    --input: 0 0% 89.8%;
    --ring: 0 0% 3.9%;
    --chart-1: 12 76% 61%;
    --chart-2: 173 58% 39%;
    --chart-3: 197 37% 24%;
    --chart-4: 43 74% 66%;
    --chart-5: 27 87% 67%;
    --radius: 0.5rem;
    --sidebar-background: 0 0% 98%;
    --sidebar-foreground: 240 5.3% 26.1%;
    --sidebar-primary: 240 5.9% 10%;
    --sidebar-primary-foreground: 0 0% 98%;
    --sidebar-accent: 240 4.8% 95.9%;
    --sidebar-accent-foreground: 240 5.9% 10%;
    --sidebar-border: 220 13% 91%;
    --sidebar-ring: 217.2 91.2% 59.8%;
  }

  .dark {
    --background: 0 0% 3.9%;
    --foreground: 0 0% 98%;
    --card: 0 0% 3.9%;
    --card-foreground: 0 0% 98%;
    --popover: 0 0% 3.9%;
    --popover-foreground: 0 0% 98%;
    --primary: 0 0% 98%;
    --primary-foreground: 0 0% 9%;
    --secondary: 0 0% 14.9%;
    --secondary-foreground: 0 0% 98%;
    --muted: 0 0% 14.9%;
    --muted-foreground: 0 0% 63.9%;
    --accent: 0 0% 14.9%;
    --accent-foreground: 0 0% 98%;
    --destructive: 0 62.8% 30.6%;
    --destructive-foreground: 0 0% 98%;
    --border: 0 0% 14.9%;
    --input: 0 0% 14.9%;
    --ring: 0 0% 83.1%;
    --chart-1: 220 70% 50%;
    --chart-2: 160 60% 45%;
    --chart-3: 30 80% 55%;
    --chart-4: 280 65% 60%;
    --chart-5: 340 75% 55%;
    --sidebar-background: 240 5.9% 10%;
    --sidebar-foreground: 240 4.8% 95.9%;
    --sidebar-primary: 224.3 76.3% 48%;
    --sidebar-primary-foreground: 0 0% 100%;
    --sidebar-accent: 240 3.7% 15.9%;
    --sidebar-accent-foreground: 240 4.8% 95.9%;
    --sidebar-border: 240 3.7% 15.9%;
    --sidebar-ring: 217.2 91.2% 59.8%;
  }
}



@layer base {
  * {
    @apply border-border outline-ring/50;
  }

  body {
    @apply bg-background text-foreground;
  }
}
```

---

## 5. Sanity check
- Every verbatim block in `BACKUP-Source-*.md` was read from the real file before writing and matches byte-for-byte (modulo the leading-line numbering which is stripped in the fenced block).
- Every boiled-down descriptor above contains the exports + variants + key props needed to rebuild without guessing; all `src/components/ui/*` are stock shadcn/ui with no customization.
- Entity schemas (`base44/entities/*.jsonc`) are platform-managed and excluded by design; recreate via the Base44 entity editor (schemas documented separately in `src/REPAIRX_HANDOFF.md`).