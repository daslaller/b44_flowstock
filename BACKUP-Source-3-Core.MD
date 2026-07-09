# RepairX — Verbatim Source · Core

> Each block is the exact contents of the file at the heading path. Recreate by writing each block back to its path.

# #src/App.jsx
```jsx
import { Toaster } from "@/components/ui/toaster"
import { QueryClientProvider } from '@tanstack/react-query'
import { queryClientInstance } from '@/lib/query-client'
import { BrowserRouter as Router, Route, Routes } from 'react-router-dom';
import PageNotFound from './lib/PageNotFound';
import { AuthProvider, useAuth } from '@/lib/AuthContext';
import UserNotRegisteredError from '@/components/UserNotRegisteredError';
import { CompanyProvider, useCompany } from '@/context/CompanyContext';
import Layout from './Layout.jsx';
import { RepairModalProvider } from '@/context/RepairModalContext';
import Dashboard from './pages/Dashboard.jsx';
import Kanban from './pages/Kanban';
import Inventory from './pages/Inventory';
import Onboarding from './pages/Onboarding';
import RepairIntake from './pages/RepairIntake';
import PurchaseOrders from './pages/PurchaseOrders';
import CannedMessages from './pages/CannedMessages';
import CustomerPurchases from './pages/CustomerPurchases';
import Settings from './pages/Settings';

const AppRoutes = () => {
  const { activeCompany, isLoading: companyLoading, currentUser } = useCompany();

  if (companyLoading) {
    return (
      <div className="fixed inset-0 flex items-center justify-center">
        <div className="w-8 h-8 border-4 border-slate-200 border-t-blue-600 rounded-full animate-spin"></div>
      </div>
    );
  }

  // No company yet — show onboarding
  if (currentUser && !activeCompany) {
    return <Onboarding />;
  }

  return (
    <RepairModalProvider>
    <Layout>
      <Routes>
        <Route path="/" element={<Dashboard />} />
        <Route path="/Dashboard" element={<Dashboard />} />
        <Route path="/Kanban" element={<Kanban />} />
        <Route path="/Inventory" element={<Inventory />} />
        <Route path="/repair/new" element={<RepairIntake />} />
        <Route path="/PurchaseOrders" element={<PurchaseOrders />} />
        <Route path="/CannedMessages" element={<CannedMessages />} />
        <Route path="/CustomerPurchases" element={<CustomerPurchases />} />
        <Route path="/Settings" element={<Settings />} />
        <Route path="*" element={<PageNotFound />} />
      </Routes>
    </Layout>
    </RepairModalProvider>
  );
};

const AuthenticatedApp = () => {
  const { isLoadingAuth, isLoadingPublicSettings, authError, navigateToLogin } = useAuth();

  if (isLoadingPublicSettings || isLoadingAuth) {
    return (
      <div className="fixed inset-0 flex items-center justify-center">
        <div className="w-8 h-8 border-4 border-slate-200 border-t-slate-800 rounded-full animate-spin"></div>
      </div>
    );
  }

  if (authError) {
    if (authError.type === 'user_not_registered') return <UserNotRegisteredError />;
    if (authError.type === 'auth_required') { navigateToLogin(); return null; }
  }

  return (
    <CompanyProvider>
      <AppRoutes />
    </CompanyProvider>
  );
};

function App() {
  return (
    <AuthProvider>
      <QueryClientProvider client={queryClientInstance}>
        <Router>
          <AuthenticatedApp />
        </Router>
        <Toaster />
      </QueryClientProvider>
    </AuthProvider>
  );
}

export default App
```

# #src/Layout.jsx
```jsx
import React, { useState } from "react";
import { Link, useLocation } from "react-router-dom";
import { useCompany } from "@/context/CompanyContext";
import { base44 } from "@/api/base44Client";
import { LayoutDashboard, Wrench, Package, Menu, X, LogOut, ShoppingCart, MessageSquare, Smartphone, Settings } from "lucide-react";
import { cn } from "@/lib/utils";

const navItems = [
  { label: "Dashboard",       path: "/",               icon: LayoutDashboard },
  { label: "Repairs",         path: "/Kanban",          icon: Wrench },
  { label: "Inventory",       path: "/Inventory",       icon: Package },
  { label: "Purchase Orders", path: "/PurchaseOrders",  icon: ShoppingCart },
  { label: "Canned Messages", path: "/CannedMessages",  icon: MessageSquare },
  { label: "Customer Purchases", path: "/CustomerPurchases", icon: Smartphone },
  { label: "Settings",        path: "/Settings",         icon: Settings },
];

export default function Layout({ children }) {
  const location = useLocation();
  const { activeCompany } = useCompany();
  const [sidebarOpen, setSidebarOpen] = useState(false);

  const handleLogout = () => base44.auth.logout("/");

  return (
    <div className="flex h-screen bg-slate-50 overflow-hidden">
      {sidebarOpen && (
        <div className="fixed inset-0 z-20 bg-black/40 lg:hidden" onClick={() => setSidebarOpen(false)} />
      )}

      <aside className={cn(
        "fixed inset-y-0 left-0 z-30 w-60 bg-slate-900 flex flex-col transition-transform duration-200 lg:static lg:translate-x-0",
        sidebarOpen ? "translate-x-0" : "-translate-x-full"
      )}>
        <div className="flex items-center justify-between px-5 py-4 border-b border-slate-700">
          <div className="flex items-center gap-2">
            <div className="w-7 h-7 rounded-lg bg-blue-500 flex items-center justify-center">
              <Wrench className="w-4 h-4 text-white" />
            </div>
            <span className="text-white font-bold text-lg">RepairX</span>
          </div>
          <button onClick={() => setSidebarOpen(false)} className="lg:hidden text-slate-400 hover:text-white">
            <X className="w-5 h-5" />
          </button>
        </div>

        {activeCompany && (
          <div className="px-4 py-3 border-b border-slate-700">
            <p className="text-slate-400 text-xs uppercase tracking-wider mb-1">Shop</p>
            <p className="text-white font-semibold text-sm truncate">{activeCompany.name}</p>
          </div>
        )}

        <nav className="flex-1 px-3 py-4 space-y-1 overflow-y-auto">
          {navItems.map(({ label, path, icon: Icon }) => {
            const active = path === "/" ? location.pathname === "/" : location.pathname.startsWith(path);
            return (
              <Link
                key={path}
                to={path}
                onClick={() => setSidebarOpen(false)}
                className={cn(
                  "flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-medium transition-colors",
                  active
                    ? "bg-blue-600 text-white"
                    : "text-slate-400 hover:bg-slate-800 hover:text-white"
                )}
              >
                <Icon className="w-4 h-4" />
                {label}
              </Link>
            );
          })}
        </nav>

        <div className="px-4 py-4 border-t border-slate-700">
          <button
            onClick={handleLogout}
            className="flex items-center gap-2 text-slate-400 hover:text-white text-sm w-full transition-colors"
          >
            <LogOut className="w-4 h-4" />
            Sign out
          </button>
        </div>
      </aside>

      <div className="flex-1 flex flex-col min-w-0 overflow-hidden">
        <header className="lg:hidden flex items-center gap-3 px-4 py-3 bg-white border-b border-slate-200">
          <button onClick={() => setSidebarOpen(true)} className="text-slate-600">
            <Menu className="w-5 h-5" />
          </button>
          <div className="flex items-center gap-2">
            <div className="w-6 h-6 rounded bg-blue-500 flex items-center justify-center">
              <Wrench className="w-3 h-3 text-white" />
            </div>
            <span className="font-bold text-slate-800">RepairX</span>
          </div>
        </header>

        <main className="flex-1 overflow-y-auto">
          {children}
        </main>
      </div>
    </div>
  );
}
```

# #src/context/CompanyContext.jsx
```jsx
import React, { createContext, useContext, useState, useEffect } from 'react';
import { base44 } from '@/api/base44Client';
import { Company, UserCompany } from '@/entities/all';

const CompanyContext = createContext(null);

export function CompanyProvider({ children }) {
  const [currentUser, setCurrentUser] = useState(null);
  const [activeCompany, setActiveCompany] = useState(null);
  const [userCompanies, setUserCompanies] = useState([]);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    initCompanyContext();
  }, []);

  const initCompanyContext = async () => {
    setIsLoading(true);
    try {
      const user = await base44.auth.me();
      setCurrentUser(user);

      const memberships = await UserCompany.filter({ user_id: user.id, status: 'active' });
      if (memberships.length === 0) {
        setIsLoading(false);
        return;
      }

      const companyIds = memberships.map(m => m.company_id);
      const allCompanies = await Company.list();
      const myCompanies = allCompanies.filter(c => companyIds.includes(c.id));
      setUserCompanies(myCompanies);

      // Auto-select saved company or first available
      const savedCompanyId = localStorage.getItem('repairx_active_company');
      const toActivate = myCompanies.find(c => c.id === savedCompanyId) || myCompanies[0];
      if (toActivate) {
        setActiveCompany(toActivate);
        localStorage.setItem('repairx_active_company', toActivate.id);
      }
    } catch (e) {
      console.error('CompanyContext init error:', e);
    }
    setIsLoading(false);
  };

  const switchCompany = (company) => {
    setActiveCompany(company);
    localStorage.setItem('repairx_active_company', company.id);
  };

  const refreshCompanies = () => initCompanyContext();

  return (
    <CompanyContext.Provider value={{ currentUser, activeCompany, userCompanies, isLoading, switchCompany, refreshCompanies }}>
      {children}
    </CompanyContext.Provider>
  );
}

export function useCompany() {
  return useContext(CompanyContext);
}
```

# #src/context/RepairModalContext.jsx
```jsx
import React, { createContext, useContext, useState, useCallback } from 'react';
import RepairDetailModal from '@/components/repair/RepairDetailModal';

const Ctx = createContext(null);
export const useRepairModal = () => useContext(Ctx);

export function RepairModalProvider({ children }) {
  const [activeJob, setActiveJob] = useState(null);
  const [refreshTick, setRefreshTick] = useState(0);

  const openRepair = useCallback((job) => setActiveJob(job), []);
  const closeRepair = useCallback(() => setActiveJob(null), []);
  const bump = useCallback(() => setRefreshTick(t => t + 1), []);

  return (
    <Ctx.Provider value={{ openRepair, closeRepair, activeJob, refreshTick, bump }}>
      {children}
      {activeJob && <RepairDetailModal job={activeJob} onClose={closeRepair} onChanged={bump} />}
    </Ctx.Provider>
  );
}
```

# #src/lib/variables.js
```js
export const CANNED_VARIABLES = [
  { key: 'customer_name',  label: 'Customer Name',  desc: "Customer's full name" },
  { key: 'customer_phone', label: 'Customer Phone', desc: "Customer's phone number" },
  { key: 'customer_email', label: 'Customer Email', desc: "Customer's email address" },
  { key: 'ticket_id',      label: 'Ticket ID',      desc: 'Repair job ID (short)' },
  { key: 'job_title',      label: 'Job Title',      desc: 'Job title / summary' },
  { key: 'device_model',   label: 'Device Model',   desc: 'Device model' },
  { key: 'device_type',    label: 'Device Type',    desc: 'Device type' },
  { key: 'status',         label: 'Status',         desc: 'Current repair status' },
  { key: 'due_date',       label: 'Due Date',       desc: 'Due / collection date' },
  { key: 'shop_name',      label: 'Shop Name',      desc: 'Your shop name' },
];

export const JOB_VARIABLES = [
  ...CANNED_VARIABLES,
  { key: 'assignee',          label: 'Assignee',          desc: 'Assigned technician' },
  { key: 'issue_description', label: 'Issue Description', desc: 'Initial issue notes' },
  { key: 'priority',          label: 'Priority',          desc: 'Job priority' },
];
``