# RepairX — Verbatim Source · Pages

> Each block is the exact contents of the file at the heading path. Recreate by writing each block back to its path.

# #src/pages/Dashboard.jsx
```jsx
import React, { useState, useEffect } from "react";
import { base44 } from "@/api/base44Client";
import { useCompany } from "@/context/CompanyContext";
import { CheckCircle, DollarSign, AlertTriangle, Wrench, Plus, TrendingUp, Clock, Zap, Loader2 } from "lucide-react";
import { Skeleton } from "@/components/ui/skeleton";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { useNavigate } from "react-router-dom";
import { useRepairModal } from "@/context/RepairModalContext";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { format, formatDistanceToNow } from "date-fns";

const STATUS_CONFIG = {
  intake:        { label: 'Intake',         color: 'bg-slate-100 text-slate-700' },
  diagnosis:     { label: 'Diagnosis',      color: 'bg-blue-100 text-blue-700' },
  waiting_parts: { label: 'Waiting Parts',  color: 'bg-yellow-100 text-yellow-700' },
  in_repair:     { label: 'In Repair',      color: 'bg-orange-100 text-orange-700' },
  quality_check: { label: 'Quality Check',  color: 'bg-purple-100 text-purple-700' },
  ready:         { label: 'Ready',          color: 'bg-green-100 text-green-700' },
  collected:     { label: 'Collected',      color: 'bg-emerald-100 text-emerald-700' },
  cancelled:     { label: 'Cancelled',      color: 'bg-red-100 text-red-700' },
};

function QuickIntake() {
  const navigate = useNavigate();
  const { activeCompany } = useCompany();
  const [input, setInput] = useState('');
  const [isParsing, setIsParsing] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!input.trim()) return;
    setIsParsing(true);
    try {
      const result = await base44.integrations.Core.InvokeLLM({
        prompt: `Parse this repair request: "${input}". Extract: customer_name, device_model, brand, device_type (Phone/Laptop/Tablet/Desktop/Other), service_title, issue_description, estimated_duration_minutes, tags (array), suggested_price_note.`,
        response_json_schema: {
          type: 'object',
          properties: {
            customer_name: { type: 'string' },
            device_model: { type: 'string' },
            brand: { type: 'string' },
            device_type: { type: 'string' },
            service_title: { type: 'string' },
            issue_description: { type: 'string' },
            estimated_duration_minutes: { type: 'number' },
            tags: { type: 'array', items: { type: 'string' } },
            suggested_price_note: { type: 'string' }
          }
        }
      });
      // Navigate to intake with pre-parsed state
      navigate('/repair/new', { state: { parsed: result, rawInput: input } });
    } catch (e) {
      console.error(e);
    }
    setIsParsing(false);
  };

  return (
    <Card className="border-0 shadow-md bg-gradient-to-r from-blue-600 to-purple-700">
      <CardContent className="p-4">
        <p className="text-blue-100 text-xs font-medium mb-2 flex items-center gap-1">
          <Zap className="w-3 h-3" /> Quick Intake — type the repair and hit Enter
        </p>
        <form onSubmit={handleSubmit} className="flex gap-2">
          <Input
            value={input}
            onChange={(e) => setInput(e.target.value)}
            placeholder="e.g. John Smith — iPhone 15 Pro screen replacement"
            className="flex-1 bg-white/10 border-white/20 text-white placeholder:text-blue-200 focus:bg-white/20 h-11"
            disabled={isParsing} />
          
          <Button type="submit" disabled={isParsing || !input.trim()} className="bg-white text-blue-700 hover:bg-blue-50 h-11 px-5 font-semibold">
            {isParsing ? <Loader2 className="w-4 h-4 animate-spin" /> : <><Zap className="w-4 h-4 mr-1" /> Go</>}
          </Button>
        </form>
      </CardContent>
    </Card>);

}

function MetricCard({ title, value, icon: Icon, gradient, sub }) {
  return (
    <Card className="border-0 shadow-md bg-white overflow-hidden">
      <CardContent className="p-5">
        <div className="flex justify-between items-start">
          <div>
            <p className="text-sm text-slate-500 font-medium">{title}</p>
            <p className="text-3xl font-bold text-slate-900 mt-1">{value}</p>
            {sub && <p className="text-xs text-slate-400 mt-1">{sub}</p>}
          </div>
          <div className={`p-3 rounded-xl ${gradient}`}>
            <Icon className="w-5 h-5 text-white" />
          </div>
        </div>
      </CardContent>
    </Card>);

}

export default function Dashboard() {
  const { activeCompany } = useCompany();
  const navigate = useNavigate();
  const { openRepair, refreshTick } = useRepairModal();
  const [jobs, setJobs] = useState([]);
  const [inventory, setInventory] = useState([]);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {if (activeCompany) loadData();}, [activeCompany]);

  useEffect(() => {
    if (!refreshTick) return;
    Promise.all([
      base44.entities.RepairJob.list('-created_date', 30),
      base44.entities.InventoryItem.list()
    ]).then(([j, inv]) => { setJobs(j); setInventory(inv); });
  }, [refreshTick]);

  const loadData = async () => {
    setIsLoading(true);
    const [j, inv] = await Promise.all([
    base44.entities.RepairJob.list('-created_date', 30),
    base44.entities.InventoryItem.list()]
    );
    setJobs(j);
    setInventory(inv);
    setIsLoading(false);
  };

  const activeJobs = jobs.filter((j) => !['collected', 'cancelled'].includes(j.status));
  const completedJobs = jobs.filter((j) => j.status === 'collected').length;
  const lowStockItems = inventory.filter((i) => (i.current_stock || 0) <= (i.min_stock_level || 0));
  const inventoryValue = inventory.reduce((s, i) => s + (i.current_stock || 0) * (i.unit_cost || 0), 0);
  const completionRate = jobs.length ? (completedJobs / jobs.length * 100).toFixed(1) : 0;

  if (isLoading) return (
    <div className="p-6 space-y-6">
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        {Array(4).fill(0).map((_, i) => <Skeleton key={i} className="h-28 rounded-xl" />)}
      </div>
      <Skeleton className="h-64 rounded-xl" />
    </div>);


  return (
    <div className="p-4 md:p-6 from-slate-50 to-blue-50 min-h-screen space-y-6 bg-[#ffffff]">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Dashboard</h1>
          <p className="text-slate-500 text-sm">{activeCompany?.name} · {format(new Date(), 'EEEE, MMM d')}</p>
        </div>
      </div>

      {/* Quick Intake */}
      <QuickIntake />

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <MetricCard title="Active Jobs" value={activeJobs.length} icon={Wrench} gradient="bg-gradient-to-br from-blue-500 to-blue-600" sub={`${completionRate}% completion rate`} />
        <MetricCard title="Completed" value={completedJobs} icon={CheckCircle} gradient="bg-gradient-to-br from-green-500 to-emerald-600" sub="All time" />
        <MetricCard title="Inventory Value" value={`$${inventoryValue.toLocaleString(undefined, { maximumFractionDigits: 0 })}`} icon={DollarSign} gradient="bg-gradient-to-br from-purple-500 to-purple-600" sub={`${inventory.length} items`} />
        <MetricCard title="Low Stock" value={lowStockItems.length} icon={AlertTriangle} gradient={lowStockItems.length > 0 ? "bg-gradient-to-br from-red-500 to-red-600" : "bg-gradient-to-br from-slate-400 to-slate-500"} sub={lowStockItems.length > 0 ? "Needs attention" : "All good"} />
      </div>

      <div className="grid lg:grid-cols-3 gap-6">
        <div className="lg:col-span-2">
          <Card className="border-0 shadow-md bg-white">
            <CardHeader className="pb-3 flex flex-row items-center justify-between">
              <CardTitle className="text-base font-bold flex items-center gap-2">
                <Clock className="w-4 h-4 text-blue-500" /> Recent Repairs
              </CardTitle>
              <Button variant="ghost" size="sm" onClick={() => navigate('/Kanban')} className="text-blue-600 text-xs">View all →</Button>
            </CardHeader>
            <CardContent className="p-0">
              {jobs.length === 0 ?
              <div className="text-center py-12 text-slate-400">
                  <Wrench className="w-10 h-10 mx-auto mb-3 opacity-40" />
                  <p className="font-medium">No repairs yet</p>
                  <Button onClick={() => navigate('/repair/new')} className="mt-3 bg-blue-600 text-white" size="sm">Create first repair</Button>
                </div> :

              <div className="divide-y divide-slate-100">
                  {jobs.slice(0, 8).map((job) =>
                <div
                  key={job.id}
                  onClick={() => openRepair(job)}
                  className="flex items-center justify-between px-5 py-3 hover:bg-slate-50 cursor-pointer transition-colors group">
                  
                      <div className="flex-1 min-w-0">
                        <p className="text-sm font-semibold text-slate-800 truncate group-hover:text-blue-700 transition-colors">{job.title}</p>
                        <p className="text-xs text-slate-400">{job.customer_name || '—'} · {formatDistanceToNow(new Date(job.created_date), { addSuffix: true })}</p>
                      </div>
                      <Badge className={`${(STATUS_CONFIG[job.status] || STATUS_CONFIG.intake).color} text-xs ml-3 flex-shrink-0`}>
                        {(STATUS_CONFIG[job.status] || { label: job.status || 'Unknown' }).label}
                      </Badge>
                    </div>
                )}
                </div>
              }
            </CardContent>
          </Card>
        </div>

        <div className="space-y-4">
          <Card className="border-0 shadow-md bg-white">
            <CardHeader className="pb-3">
              <CardTitle className="text-base font-bold flex items-center gap-2">
                <TrendingUp className="w-4 h-4 text-purple-500" /> Job Pipeline
              </CardTitle>
            </CardHeader>
            <CardContent className="space-y-2">
              {Object.entries(STATUS_CONFIG).slice(0, 6).map(([status, cfg]) => {
                const count = jobs.filter((j) => j.status === status).length;
                return (
                  <div key={status} className="flex items-center justify-between">
                    <span className="text-sm text-slate-600">{cfg.label}</span>
                    <Badge className={`${cfg.color} text-xs min-w-[1.5rem] justify-center`}>{count}</Badge>
                  </div>);

              })}
            </CardContent>
          </Card>

          {lowStockItems.length > 0 &&
          <Card className="border-0 shadow-md bg-red-50 border border-red-100">
              <CardHeader className="pb-2">
                <CardTitle className="text-sm font-bold text-red-700 flex items-center gap-2">
                  <AlertTriangle className="w-4 h-4" /> Low Stock ({lowStockItems.length})
                </CardTitle>
              </CardHeader>
              <CardContent className="space-y-2">
                {lowStockItems.slice(0, 4).map((item) =>
              <div key={item.id} className="flex justify-between items-center text-xs">
                    <span className="text-slate-700 font-medium truncate">{item.name}</span>
                    <Badge variant="destructive" className="text-xs">{item.current_stock}</Badge>
                  </div>
              )}
                {lowStockItems.length > 4 &&
              <p className="text-xs text-red-600 font-medium">+{lowStockItems.length - 4} more items</p>
              }
              </CardContent>
            </Card>
          }
        </div>
      </div>
    </div>);

}
```

# #src/pages/Kanban.jsx
```jsx
import React, { useState, useEffect } from 'react';
import { DragDropContext } from '@hello-pangea/dnd';
import { base44 } from '@/api/base44Client';
import { Plus, Filter } from 'lucide-react';
import { Button } from '@/components/ui/button';
import { useNavigate } from 'react-router-dom';
import { useRepairModal } from '@/context/RepairModalContext';

import KanbanColumn from '../components/kanban/KanbanColumn';
import RepairJobFormModal from '../components/kanban/RepairJobFormModal';

const RepairJob = base44.entities.RepairJob;

export const COLUMNS_CONFIG = [
{ id: 'intake', title: 'Intake', color: 'bg-slate-200' },
{ id: 'diagnosis', title: 'Diagnosis', color: 'bg-blue-200' },
{ id: 'waiting_parts', title: 'Waiting Parts', color: 'bg-yellow-200' },
{ id: 'in_repair', title: 'In Repair', color: 'bg-orange-200' },
{ id: 'quality_check', title: 'Quality Check', color: 'bg-purple-200' },
{ id: 'ready', title: 'Ready', color: 'bg-green-200' }];


export default function KanbanPage() {
  const navigate = useNavigate();
  const { openRepair, refreshTick } = useRepairModal();
  const [columns, setColumns] = useState(new Map());
  const [isLoading, setIsLoading] = useState(true);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [defaultStatus, setDefaultStatus] = useState('intake');

  useEffect(() => {
    loadKanbanData();
  }, []);

  useEffect(() => {
    if (!refreshTick) return;
    RepairJob.list('-updated_date').then(jobs => {
      const nc = new Map();
      COLUMNS_CONFIG.forEach(c => nc.set(c.id, []));
      jobs.forEach(j => { if (nc.has(j.status)) nc.get(j.status).push(j); });
      setColumns(nc);
    });
  }, [refreshTick]);

  const loadKanbanData = async () => {
    setIsLoading(true);
    try {
      const jobs = await RepairJob.list('-updated_date');
      const newColumns = new Map();
      COLUMNS_CONFIG.forEach((col) => newColumns.set(col.id, []));
      jobs.forEach((job) => {
        if (newColumns.has(job.status)) {
          newColumns.get(job.status).push(job);
        }
        // Jobs with unrecognised statuses (collected/cancelled) are simply not shown
      });
      setColumns(newColumns);
    } catch (error) {
      console.error('Error loading Kanban data:', error);
    }
    setIsLoading(false);
  };

  const handleDragEnd = async (result) => {
    const { destination, source, draggableId } = result;
    if (!destination || destination.droppableId === source.droppableId && destination.index === source.index) return;

    const startId = source.droppableId;
    const endId = destination.droppableId;
    const newColumns = new Map(columns);
    const startCol = Array.from(newColumns.get(startId) || []);
    const endCol = startId === endId ? startCol : Array.from(newColumns.get(endId) || []);
    const [moved] = startCol.splice(source.index, 1);
    endCol.splice(destination.index, 0, moved);
    newColumns.set(startId, startCol);
    newColumns.set(endId, endCol);
    setColumns(newColumns);

    try {
      await RepairJob.update(draggableId, { status: endId });
    } catch {
      loadKanbanData();
    }
  };

  const openNewJobModal = (status = 'intake') => {
    setDefaultStatus(status);
    setIsModalOpen(true);
  };

  const handleCardClick = (job) => {
    openRepair(job);
  };

  const handleSaveJob = async () => {
    setIsModalOpen(false);
    await loadKanbanData();
  };

  const handleDeleteJob = async (jobId) => {
    // Optimistic remove
    const newColumns = new Map(columns);
    newColumns.forEach((jobs, colId) => {
      newColumns.set(colId, jobs.filter(j => j.id !== jobId));
    });
    setColumns(newColumns);
    await RepairJob.delete(jobId);
  };

  return (
    <div className="flex flex-col h-full min-h-screen p-4 md:p-6 from-slate-50 to-blue-50 bg-gradient-to-br">
      <header className="flex flex-col md:flex-row justify-between items-start md:items-center mb-6 gap-4">
        <div>
          <h1 className="text-3xl font-bold text-slate-900">Repair Board</h1>
          <p className="text-slate-500 mt-1">Drag cards across columns to update status.</p>
        </div>
        <Button onClick={() => openNewJobModal()} className="gap-2 bg-blue-600 hover:bg-blue-700 text-white">
          <Plus className="w-4 h-4" /> New Repair Job
        </Button>
      </header>

      <div className="flex gap-4 overflow-x-auto pb-4 flex-1">
        <DragDropContext onDragEnd={handleDragEnd}>
          {COLUMNS_CONFIG.map((config) =>
          <KanbanColumn
            key={config.id}
            columnId={config.id}
            title={config.title}
            tickets={columns.get(config.id) || []}
            onCardClick={handleCardClick}
            onAddCard={() => openNewJobModal(config.id)}
            onDeleteCard={handleDeleteJob}
            headerColor={config.color}
            isLoading={isLoading} />

          )}
        </DragDropContext>
      </div>

      <RepairJobFormModal
        isOpen={isModalOpen}
        onClose={() => setIsModalOpen(false)}
        onSave={handleSaveJob}
        defaultStatus={defaultStatus} />
      
    </div>);

}
```

# #src/pages/Inventory.jsx
```jsx
import React, { useState, useEffect } from 'react';
import { InventoryItem } from '@/entities/all';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Plus, Search, LayoutGrid, List } from 'lucide-react';
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogDescription } from '@/components/ui/dialog';
import { Skeleton } from '@/components/ui/skeleton';

import InventoryList from '../components/inventory/InventoryList';
import ItemForm from '../components/inventory/ItemForm';

export default function InventoryPage() {
  const [items, setItems] = useState([]);
  const [filteredItems, setFilteredItems] = useState([]);
  const [isLoading, setIsLoading] = useState(true);
  const [isSheetOpen, setIsSheetOpen] = useState(false);
  const [editingItem, setEditingItem] = useState(null);
  const [searchTerm, setSearchTerm] = useState('');
  const [viewMode, setViewMode] = useState('grid'); // 'grid' or 'list'
  const [typeFilter, setTypeFilter] = useState('all');

  useEffect(() => {
    loadItems();
  }, []);

  useEffect(() => {
    const results = items.filter(item =>
      (item.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
      item.sku.toLowerCase().includes(searchTerm.toLowerCase())) &&
      (typeFilter === 'all' || item.item_type === typeFilter)
    );
    setFilteredItems(results);
  }, [searchTerm, items, typeFilter]);

  const loadItems = async () => {
    setIsLoading(true);
    try {
      const fetchedItems = await InventoryItem.list('-created_date');
      setItems(fetchedItems);
      setFilteredItems(fetchedItems);
    } catch (error) {
      console.error("Failed to load inventory items:", error);
    }
    setIsLoading(false);
  };

  const openSheet = (item = null) => {
    setEditingItem(item);
    setIsSheetOpen(true);
  };

  const closeSheet = () => {
    setEditingItem(null);
    setIsSheetOpen(false);
  };

  const handleSave = () => {
    closeSheet();
    loadItems();
  };
  
  const renderSkeletons = () => (
    <div className={`grid ${viewMode === 'grid' ? 'grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4' : 'grid-cols-1'} gap-6`}>
      {Array(8).fill(0).map((_, i) => (
        <Skeleton key={i} className="h-64 w-full rounded-xl bg-slate-200" />
      ))}
    </div>
  );

  return (
    <div className="p-4 md:p-8 bg-gradient-to-br from-slate-50 to-blue-50 min-h-screen">
      <div className="max-w-7xl mx-auto">
        <header className="flex flex-col md:flex-row justify-between items-start md:items-center mb-8 gap-4">
          <div>
            <h1 className="text-3xl md:text-4xl font-bold bg-gradient-to-r from-slate-900 to-slate-700 bg-clip-text text-transparent">
              Inventory Management
            </h1>
            <p className="text-slate-600 mt-2">
              Track parts, components, and products.
            </p>
          </div>
          <Button onClick={() => openSheet()} className="gap-2 bg-gradient-to-r from-blue-500 to-blue-600 hover:from-blue-600 hover:to-blue-700 text-white">
            <Plus className="w-4 h-4" /> Add New Item
          </Button>
        </header>

        <div className="mb-4 flex items-center gap-2 flex-wrap">
          {['all','part','service','repair'].map(t => (
            <button key={t} onClick={() => setTypeFilter(t)} className={`px-3 py-1.5 rounded-lg text-sm font-medium capitalize transition-colors ${typeFilter===t ? 'bg-blue-600 text-white' : 'bg-white text-slate-600 border border-slate-200 hover:bg-slate-50'}`}>{t}</button>
          ))}
        </div>
        <div className="mb-6 flex items-center gap-4">
          <div className="relative flex-grow">
            <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-5 h-5 text-slate-400" />
            <Input
              type="text"
              placeholder="Search by name or SKU..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="pl-10"
            />
          </div>
          <div className="flex items-center gap-1 p-1 bg-slate-200 rounded-lg">
            <Button size="icon" variant={viewMode === 'grid' ? 'secondary' : 'ghost'} onClick={() => setViewMode('grid')}>
              <LayoutGrid className="w-5 h-5" />
            </Button>
            <Button size="icon" variant={viewMode === 'list' ? 'secondary' : 'ghost'} onClick={() => setViewMode('list')}>
              <List className="w-5 h-5" />
            </Button>
          </div>
        </div>

        {isLoading ? renderSkeletons() : (
          <InventoryList items={filteredItems} onEdit={openSheet} onDataChange={loadItems} viewMode={viewMode} />
        )}

        <Dialog open={isSheetOpen} onOpenChange={setIsSheetOpen}>
          <DialogContent className="sm:max-w-2xl max-h-[90vh] overflow-y-auto bg-white">
            <DialogHeader>
              <DialogTitle className="text-2xl font-bold text-slate-800">
                {editingItem ? 'Edit Inventory Item' : 'Add New Inventory Item'}
              </DialogTitle>
              <DialogDescription>
                {editingItem ? 'Update the details for this item.' : 'Fill in the details for the new item.'}
              </DialogDescription>
            </DialogHeader>
            <ItemForm item={editingItem} onSave={handleSave} users={[]} />
          </DialogContent>
        </Dialog>
      </div>
    </div>
  );
}
```

# #src/pages/Onboarding.jsx
```jsx
import React, { useState } from 'react';
import { base44 } from '@/api/base44Client';
import { Company, UserCompany } from '@/entities/all';
import { useCompany } from '@/context/CompanyContext';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '@/components/ui/card';
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs';
import { Zap, Building2, KeyRound, Loader2 } from 'lucide-react';

function generateJoinCode() {
  return Math.random().toString(36).substring(2, 8).toUpperCase();
}

export default function Onboarding() {
  const { currentUser, refreshCompanies } = useCompany();
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState('');

  // Create company state
  const [companyName, setCompanyName] = useState('');
  const [companyEmail, setCompanyEmail] = useState('');

  // Join company state
  const [joinCode, setJoinCode] = useState('');

  const handleCreateCompany = async (e) => {
    e.preventDefault();
    setIsLoading(true);
    setError('');
    try {
      const code = generateJoinCode();
      const company = await Company.create({
        name: companyName,
        email: companyEmail,
        owner_id: currentUser.id,
        join_code: code
      });
      await UserCompany.create({
        user_id: currentUser.id,
        company_id: company.id,
        role: 'super_admin',
        status: 'active',
        user_email: currentUser.email,
        user_name: currentUser.full_name
      });
      await refreshCompanies();
    } catch (err) {
      setError('Failed to create company. Please try again.');
    }
    setIsLoading(false);
  };

  const handleJoinCompany = async (e) => {
    e.preventDefault();
    setIsLoading(true);
    setError('');
    try {
      const allCompanies = await Company.list();
      const match = allCompanies.find(c => c.join_code === joinCode.toUpperCase().trim());
      if (!match) {
        setError('Invalid join code. Please check and try again.');
        setIsLoading(false);
        return;
      }
      await UserCompany.create({
        user_id: currentUser.id,
        company_id: match.id,
        role: 'technician',
        status: 'pending',
        user_email: currentUser.email,
        user_name: currentUser.full_name
      });
      setError('Join request sent! An admin needs to approve your request.');
    } catch (err) {
      setError('Failed to send join request. Please try again.');
    }
    setIsLoading(false);
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-900 via-blue-950 to-slate-900 flex items-center justify-center p-4">
      <div className="w-full max-w-md space-y-8">
        <div className="text-center">
          <div className="w-16 h-16 bg-gradient-to-br from-blue-400 to-purple-500 rounded-2xl flex items-center justify-center mx-auto mb-4 shadow-xl">
            <Zap className="w-9 h-9 text-white" />
          </div>
          <h1 className="text-4xl font-bold text-white">RepairX</h1>
          <p className="text-blue-300 mt-2">Welcome, {currentUser?.full_name?.split(' ')[0]}. Let's get you set up.</p>
        </div>

        <Tabs defaultValue="create">
          <TabsList className="w-full bg-white/10 text-white">
            <TabsTrigger value="create" className="flex-1 data-[state=active]:bg-white data-[state=active]:text-slate-900">
              <Building2 className="w-4 h-4 mr-2" /> Create Company
            </TabsTrigger>
            <TabsTrigger value="join" className="flex-1 data-[state=active]:bg-white data-[state=active]:text-slate-900">
              <KeyRound className="w-4 h-4 mr-2" /> Join Company
            </TabsTrigger>
          </TabsList>

          <TabsContent value="create">
            <Card className="bg-white/10 border-white/20 text-white">
              <CardHeader>
                <CardTitle>Create your repair shop</CardTitle>
                <CardDescription className="text-blue-300">You'll be the super admin.</CardDescription>
              </CardHeader>
              <CardContent>
                <form onSubmit={handleCreateCompany} className="space-y-4">
                  <div className="space-y-2">
                    <Label className="text-white">Shop / Company Name</Label>
                    <Input value={companyName} onChange={e => setCompanyName(e.target.value)} placeholder="e.g. FixIt Pro" required className="bg-white/10 border-white/20 text-white placeholder:text-white/40" />
                  </div>
                  <div className="space-y-2">
                    <Label className="text-white">Business Email</Label>
                    <Input type="email" value={companyEmail} onChange={e => setCompanyEmail(e.target.value)} placeholder="shop@email.com" className="bg-white/10 border-white/20 text-white placeholder:text-white/40" />
                  </div>
                  {error && <p className="text-red-400 text-sm">{error}</p>}
                  <Button type="submit" disabled={isLoading} className="w-full bg-gradient-to-r from-blue-500 to-purple-500 hover:from-blue-600 hover:to-purple-600 text-white">
                    {isLoading ? <Loader2 className="w-4 h-4 animate-spin mr-2" /> : null}
                    Create Company
                  </Button>
                </form>
              </CardContent>
            </Card>
          </TabsContent>

          <TabsContent value="join">
            <Card className="bg-white/10 border-white/20 text-white">
              <CardHeader>
                <CardTitle>Join an existing company</CardTitle>
                <CardDescription className="text-blue-300">Ask your admin for the 6-character join code.</CardDescription>
              </CardHeader>
              <CardContent>
                <form onSubmit={handleJoinCompany} className="space-y-4">
                  <div className="space-y-2">
                    <Label className="text-white">Join Code</Label>
                    <Input value={joinCode} onChange={e => setJoinCode(e.target.value)} placeholder="e.g. AB12CD" maxLength={6} className="bg-white/10 border-white/20 text-white placeholder:text-white/40 text-center text-2xl tracking-widest uppercase font-mono" required />
                  </div>
                  {error && <p className={`text-sm ${error.includes('sent') ? 'text-green-400' : 'text-red-400'}`}>{error}</p>}
                  <Button type="submit" disabled={isLoading} className="w-full bg-gradient-to-r from-blue-500 to-purple-500 hover:from-blue-600 hover:to-purple-600 text-white">
                    {isLoading ? <Loader2 className="w-4 h-4 animate-spin mr-2" /> : null}
                    Request to Join
                  </Button>
                </form>
              </CardContent>
            </Card>
          </TabsContent>
        </Tabs>
      </div>
    </div>
  );
}
```

# #src/pages/RepairIntake.jsx
```jsx
import React, { useState } from 'react';
import { base44 } from '@/api/base44Client';
import { RepairJob, Customer, Asset } from '@/entities/all';
import { useCompany } from '@/context/CompanyContext';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';
import { Label } from '@/components/ui/label';
import { Badge } from '@/components/ui/badge';
import { Card, CardContent } from '@/components/ui/card';
import { Zap, Loader2, CheckCircle, Edit3, Clock, User, Smartphone, Wrench } from 'lucide-react';
import { useNavigate, useLocation } from 'react-router-dom';
import { useRepairModal } from '@/context/RepairModalContext';

export default function RepairIntake() {
  const { activeCompany } = useCompany();
  const navigate = useNavigate();
  const location = useLocation();
  const { openRepair } = useRepairModal();

  const preState = location.state || {};
  const [step, setStep] = useState(preState.parsed ? 2 : 1);
  const [rawInput, setRawInput] = useState(preState.rawInput || '');
  const [isParsing, setIsParsing] = useState(false);
  const [isSaving, setIsSaving] = useState(false);

  const [parsed, setParsed] = useState(preState.parsed || null);
  // Step 3 extra fields
  const [contact, setContact] = useState('');
  const [extraNotes, setExtraNotes] = useState('');
  const [dueDate, setDueDate] = useState('');

  const handleParse = async () => {
    if (!rawInput.trim()) return;
    setIsParsing(true);
    try {
      const result = await base44.integrations.Core.InvokeLLM({
        prompt: `You are a repair shop intake assistant. Parse the following customer repair request into structured data.

Input: "${rawInput}"

Extract:
- customer_name: full name if present
- device_model: full device model (e.g. "iPhone 16 Pro Max")
- brand: brand name (e.g. "Apple", "Samsung", "Dell")
- device_type: one of Phone, Laptop, Tablet, Desktop, Other
- service_title: concise repair title (e.g. "Screen Replacement - Original")
- issue_description: initial damage/issue notes inferred from input
- estimated_duration_minutes: your best estimate for repair time as a number (e.g. 45)
- tags: array of relevant tags (e.g. ["screen", "original parts"])
- suggested_price_note: brief pricing hint if inferable, else null

Be generous with inference. Return structured JSON only.`,
        response_json_schema: {
          type: 'object',
          properties: {
            customer_name: { type: 'string' },
            device_model: { type: 'string' },
            brand: { type: 'string' },
            device_type: { type: 'string' },
            service_title: { type: 'string' },
            issue_description: { type: 'string' },
            estimated_duration_minutes: { type: 'number' },
            tags: { type: 'array', items: { type: 'string' } },
            suggested_price_note: { type: 'string' }
          }
        }
      });
      setParsed(result);
      setStep(2);
    } catch (e) {
      console.error('AI parse error:', e);
    }
    setIsParsing(false);
  };

  const handleConfirmAndContinue = () => {
    setStep(3);
  };

  const handleSave = async () => {
    setIsSaving(true);
    try {
      // Find or create customer
      let customer = null;
      if (parsed.customer_name) {
        const existing = await Customer.filter({ company_id: activeCompany.id, name: parsed.customer_name });
        if (existing.length > 0) {
          customer = existing[0];
          if (contact && !customer.phone && !customer.email) {
            await Customer.update(customer.id, contact.includes('@') ? { email: contact } : { phone: contact });
          }
        } else {
          customer = await Customer.create({
            company_id: activeCompany.id,
            name: parsed.customer_name,
            ...(contact ? (contact.includes('@') ? { email: contact } : { phone: contact }) : {})
          });
        }
      }

      // Derive asset serial if no contact provided: phone + model slug
      const modelSlug = (parsed.device_model || 'UNKNOWN').replace(/\s+/g, '').toUpperCase().substring(0, 8);
      const phoneSlug = (contact || 'NOPHONE').replace(/\D/g, '').substring(0, 6);
      const derivedSerial = customer ? `${phoneSlug}-${modelSlug}` : null;

      // Find or create asset
      let asset = null;
      if (customer && parsed.device_model) {
        const existingAssets = await Asset.filter({ customer_id: customer.id });
        const matchedAsset = existingAssets.find(a =>
          a.model?.toLowerCase().includes(parsed.device_model?.toLowerCase())
        );
        if (matchedAsset) {
          asset = matchedAsset;
        } else {
          asset = await Asset.create({
            company_id: activeCompany.id,
            customer_id: customer.id,
            model: parsed.device_model,
            brand: parsed.brand || '',
            device_type: parsed.device_type || 'Other',
            serial_number: derivedSerial,
            condition: 'fair'
          });
        }
      }

      // Create repair job
      const job = await RepairJob.create({
        company_id: activeCompany.id,
        customer_id: customer?.id || null,
        asset_id: asset?.id || null,
        title: parsed.service_title || rawInput,
        customer_name: parsed.customer_name || '',
        customer_contact: contact,
        device_type: parsed.device_type || '',
        device_model: parsed.device_model || '',
        issue_description: extraNotes || parsed.issue_description || '',
        status: 'intake',
        priority: 'medium',
        estimated_duration_minutes: parsed.estimated_duration_minutes || 60,
        due_date: dueDate || null,
        ai_parsed: true,
        intake_raw: rawInput,
        tags: parsed.tags || []
      });

      navigate('/Kanban');
      openRepair(job);
    } catch (e) {
      console.error('Save error:', e);
    }
    setIsSaving(false);
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 to-blue-50 p-4 md:p-8">
      <div className="max-w-2xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold text-slate-900">New Repair</h1>
          <p className="text-slate-500 mt-1">Fast intake — just type what the customer says.</p>
        </div>

        {/* Step indicators */}
        <div className="flex items-center gap-2 mb-8">
          {['Intake', 'Review', 'Details'].map((s, i) => (
            <React.Fragment key={s}>
              <div className={`flex items-center gap-2 px-3 py-1 rounded-full text-sm font-medium transition-all ${step === i + 1 ? 'bg-blue-600 text-white' : step > i + 1 ? 'bg-green-100 text-green-700' : 'bg-slate-100 text-slate-400'}`}>
                {step > i + 1 ? <CheckCircle className="w-3 h-3" /> : null}
                {s}
              </div>
              {i < 2 && <div className="flex-1 h-px bg-slate-200" />}
            </React.Fragment>
          ))}
        </div>

        {/* Step 1 — Raw Input */}
        {step === 1 && (
          <Card className="shadow-lg border-0 bg-white">
            <CardContent className="p-6 space-y-4">
              <div>
                <Label className="text-base font-semibold text-slate-700 mb-2 block">What's the repair?</Label>
                <Textarea
                  value={rawInput}
                  onChange={e => setRawInput(e.target.value)}
                  placeholder={"Lars R. Heidtmann\nIphone 16 pro Max screen repair original"}
                  rows={4}
                  className="text-lg resize-none border-slate-200 focus:border-blue-400"
                  onKeyDown={e => { if (e.key === 'Enter' && e.metaKey) handleParse(); }}
                />
                <p className="text-xs text-slate-400 mt-2">Tip: Just type the customer name and what needs to be repaired. AI will do the rest. ⌘+Enter to submit.</p>
              </div>
              <Button
                onClick={handleParse}
                disabled={isParsing || !rawInput.trim()}
                className="w-full bg-gradient-to-r from-blue-500 to-purple-600 hover:from-blue-600 hover:to-purple-700 text-white h-12 text-base"
              >
                {isParsing ? (
                  <><Loader2 className="w-4 h-4 mr-2 animate-spin" /> Parsing with AI...</>
                ) : (
                  <><Zap className="w-4 h-4 mr-2" /> Parse & Continue</>
                )}
              </Button>
            </CardContent>
          </Card>
        )}

        {/* Step 2 — AI Review */}
        {step === 2 && parsed && (
          <Card className="shadow-lg border-0 bg-white">
            <CardContent className="p-6 space-y-6">
              <div className="flex items-center justify-between">
                <h2 className="text-lg font-semibold text-slate-800">AI Parsed — Review & Edit</h2>
                <Button variant="ghost" size="sm" onClick={() => setStep(1)} className="text-slate-500">
                  <Edit3 className="w-4 h-4 mr-1" /> Edit input
                </Button>
              </div>

              <div className="space-y-4">
                <ParsedField icon={<User className="w-4 h-4" />} label="Customer" value={parsed.customer_name} onChange={v => setParsed(p => ({ ...p, customer_name: v }))} />
                <ParsedField icon={<Smartphone className="w-4 h-4" />} label="Device" value={`${parsed.brand || ''} ${parsed.device_model || ''}`.trim()} onChange={v => setParsed(p => ({ ...p, device_model: v }))} />
                <ParsedField icon={<Wrench className="w-4 h-4" />} label="Service" value={parsed.service_title} onChange={v => setParsed(p => ({ ...p, service_title: v }))} />
                <ParsedField icon={<Edit3 className="w-4 h-4" />} label="Issue Notes" value={parsed.issue_description} onChange={v => setParsed(p => ({ ...p, issue_description: v }))} />
                <div className="flex items-center gap-3 p-3 rounded-xl bg-blue-50 border border-blue-100">
                  <Clock className="w-4 h-4 text-blue-500 flex-shrink-0" />
                  <div className="flex-1">
                    <p className="text-xs text-slate-500">AI Estimated Duration</p>
                    <div className="flex items-center gap-2">
                      <Input
                        type="number"
                        value={parsed.estimated_duration_minutes || 60}
                        onChange={e => setParsed(p => ({ ...p, estimated_duration_minutes: parseInt(e.target.value) }))}
                        className="w-20 h-7 text-sm"
                      />
                      <span className="text-sm text-slate-600">minutes</span>
                    </div>
                  </div>
                </div>
                {parsed.tags?.length > 0 && (
                  <div className="flex flex-wrap gap-2">
                    {parsed.tags.map(tag => <Badge key={tag} variant="secondary">{tag}</Badge>)}
                  </div>
                )}
                {parsed.suggested_price_note && (
                  <div className="p-3 rounded-xl bg-yellow-50 border border-yellow-100 text-sm text-yellow-800">
                    💡 {parsed.suggested_price_note}
                  </div>
                )}
              </div>

              <Button onClick={handleConfirmAndContinue} className="w-full bg-gradient-to-r from-blue-500 to-purple-600 text-white h-12 text-base">
                Looks good — Continue
              </Button>
            </CardContent>
          </Card>
        )}

        {/* Step 3 — Missing Details */}
        {step === 3 && (
          <Card className="shadow-lg border-0 bg-white">
            <CardContent className="p-6 space-y-6">
              <h2 className="text-lg font-semibold text-slate-800">A few more details</h2>

              <div className="space-y-4">
                <div className="space-y-2">
                  <Label>Phone number or email</Label>
                  <Input
                    value={contact}
                    onChange={e => setContact(e.target.value)}
                    placeholder="0766666666 or customer@email.com"
                  />
                </div>
                <div className="space-y-2">
                  <Label>Additional notes <span className="text-slate-400 font-normal">(optional)</span></Label>
                  <Textarea
                    value={extraNotes}
                    onChange={e => setExtraNotes(e.target.value)}
                    placeholder="e.g. cracked screen, flimmers, touch still works on lower half"
                    rows={3}
                  />
                </div>
                <div className="space-y-2">
                  <Label>Agreed completion date <span className="text-slate-400 font-normal">(optional — AI estimate: {parsed?.estimated_duration_minutes} min)</span></Label>
                  <Input
                    type="datetime-local"
                    value={dueDate}
                    onChange={e => setDueDate(e.target.value)}
                  />
                </div>
              </div>

              <div className="flex gap-3">
                <Button variant="outline" onClick={() => setStep(2)} className="flex-1">Back</Button>
                <Button
                  onClick={handleSave}
                  disabled={isSaving}
                  className="flex-2 bg-gradient-to-r from-blue-500 to-purple-600 text-white h-11 px-8"
                >
                  {isSaving ? <><Loader2 className="w-4 h-4 mr-2 animate-spin" /> Creating...</> : 'Create Repair Job'}
                </Button>
              </div>
            </CardContent>
          </Card>
        )}
      </div>
    </div>
  );
}

function ParsedField({ icon, label, value, onChange }) {
  const [editing, setEditing] = useState(false);
  return (
    <div className="flex items-center gap-3 p-3 rounded-xl bg-slate-50 border border-slate-100 group">
      <div className="text-slate-400 flex-shrink-0">{icon}</div>
      <div className="flex-1 min-w-0">
        <p className="text-xs text-slate-400 mb-0.5">{label}</p>
        {editing ? (
          <Input value={value || ''} onChange={e => onChange(e.target.value)} onBlur={() => setEditing(false)} autoFocus className="h-7 text-sm" />
        ) : (
          <p className="text-sm font-medium text-slate-800 truncate">{value || <span className="text-slate-400 italic">Not detected</span>}</p>
        )}
      </div>
      {!editing && (
        <button onClick={() => setEditing(true)} className="opacity-0 group-hover:opacity-100 transition-opacity">
          <Edit3 className="w-3.5 h-3.5 text-slate-400 hover:text-slate-700" />
        </button>
      )}
    </div>
  );
}
```

# #src/pages/PurchaseOrders.jsx
```jsx
import React, { useState, useEffect } from 'react';
import { base44 } from '@/api/base44Client';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Badge } from '@/components/ui/badge';
import { Plus, Search, Upload, FileText, PackageCheck } from 'lucide-react';
import { format } from 'date-fns';
import POStatusBadge from '@/components/po/POStatusBadge';
import POFormModal from '@/components/po/POFormModal';

const PurchaseOrder = base44.entities.PurchaseOrder;

export default function PurchaseOrdersPage() {
  const [pos, setPos] = useState([]);
  const [filtered, setFiltered] = useState([]);
  const [search, setSearch] = useState('');
  const [isLoading, setIsLoading] = useState(true);
  const [modalOpen, setModalOpen] = useState(false);
  const [editingPO, setEditingPO] = useState(null);

  useEffect(() => { loadPOs(); }, []);

  useEffect(() => {
    const q = search.toLowerCase();
    setFiltered(pos.filter(p =>
      (p.po_number || '').toLowerCase().includes(q) ||
      (p.supplier || '').toLowerCase().includes(q)
    ));
  }, [search, pos]);

  const loadPOs = async () => {
    setIsLoading(true);
    const data = await PurchaseOrder.list('-created_date');
    setPos(data);
    setFiltered(data);
    setIsLoading(false);
  };

  const openNew = () => { setEditingPO(null); setModalOpen(true); };
  const openEdit = (po) => { setEditingPO(po); setModalOpen(true); };

  const statusCounts = pos.reduce((acc, p) => { acc[p.status] = (acc[p.status] || 0) + 1; return acc; }, {});

  return (
    <div className="p-4 md:p-8 bg-gradient-to-br from-slate-50 to-blue-50 min-h-screen">
      <div className="max-w-6xl mx-auto space-y-6">
        <header className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4">
          <div>
            <h1 className="text-3xl font-bold text-slate-900">Purchase Orders</h1>
            <p className="text-slate-500 mt-1">Manage supplier orders and receive stock.</p>
          </div>
          <Button onClick={openNew} className="gap-2 bg-blue-600 hover:bg-blue-700 text-white">
            <Plus className="w-4 h-4" /> New PO
          </Button>
        </header>

        {/* Summary chips */}
        <div className="flex flex-wrap gap-2">
          {[['draft','bg-slate-100 text-slate-600'],['sent','bg-blue-100 text-blue-700'],['shipped','bg-yellow-100 text-yellow-700'],['received','bg-green-100 text-green-700']].map(([s, cls]) => (
            <span key={s} className={`px-3 py-1 rounded-full text-xs font-semibold ${cls}`}>
              {s.charAt(0).toUpperCase() + s.slice(1)}: {statusCounts[s] || 0}
            </span>
          ))}
        </div>

        {/* Search */}
        <div className="relative">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-slate-400" />
          <Input placeholder="Search by PO number or supplier…" value={search} onChange={e => setSearch(e.target.value)} className="pl-9" />
        </div>

        {/* Table */}
        <div className="bg-white rounded-xl shadow-sm border border-slate-100 overflow-hidden">
          <table className="w-full text-sm">
            <thead>
              <tr className="border-b border-slate-100 text-slate-500">
                <th className="text-left px-4 py-3 font-medium">PO #</th>
                <th className="text-left px-4 py-3 font-medium">Supplier</th>
                <th className="text-left px-4 py-3 font-medium hidden sm:table-cell">Date</th>
                <th className="text-left px-4 py-3 font-medium hidden md:table-cell">Expected</th>
                <th className="text-right px-4 py-3 font-medium hidden sm:table-cell">Total</th>
                <th className="text-left px-4 py-3 font-medium">Status</th>
                <th className="px-4 py-3"></th>
              </tr>
            </thead>
            <tbody>
              {isLoading ? (
                Array(4).fill(0).map((_, i) => (
                  <tr key={i} className="border-b border-slate-50">
                    {Array(7).fill(0).map((_, j) => (
                      <td key={j} className="px-4 py-3"><div className="h-4 bg-slate-100 rounded animate-pulse w-24" /></td>
                    ))}
                  </tr>
                ))
              ) : filtered.length === 0 ? (
                <tr><td colSpan={7} className="text-center py-12 text-slate-400">No purchase orders yet. Create one or upload an invoice to get started.</td></tr>
              ) : (
                filtered.map(po => (
                  <tr key={po.id} className="border-b border-slate-50 hover:bg-slate-50 cursor-pointer" onClick={() => openEdit(po)}>
                    <td className="px-4 py-3 font-mono text-slate-700 font-medium">{po.po_number || `#${po.id.slice(-6).toUpperCase()}`}</td>
                    <td className="px-4 py-3 font-medium text-slate-800">{po.supplier}</td>
                    <td className="px-4 py-3 text-slate-500 hidden sm:table-cell">{po.order_date ? format(new Date(po.order_date), 'MMM d, yyyy') : '—'}</td>
                    <td className="px-4 py-3 text-slate-500 hidden md:table-cell">{po.expected_date ? format(new Date(po.expected_date), 'MMM d, yyyy') : '—'}</td>
                    <td className="px-4 py-3 text-right font-medium text-slate-700 hidden sm:table-cell">${(po.total_amount || 0).toFixed(2)}</td>
                    <td className="px-4 py-3"><POStatusBadge status={po.status} /></td>
                    <td className="px-4 py-3 text-slate-400">
                      {po.ai_parsed && <FileText className="w-3.5 h-3.5 inline" title="AI parsed" />}
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>

      <POFormModal
        isOpen={modalOpen}
        po={editingPO}
        onClose={() => setModalOpen(false)}
        onSave={() => { setModalOpen(false); loadPOs(); }}
      />
    </div>
  );
}
```

# #src/pages/CannedMessages.jsx
```jsx
import React, { useState, useEffect } from 'react';
import { base44 } from '@/api/base44Client';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';
import { Label } from '@/components/ui/label';
import { Badge } from '@/components/ui/badge';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogFooter, DialogClose } from '@/components/ui/dialog';
import { Switch } from '@/components/ui/switch';
import { Plus, Edit, Trash2, MessageSquare, Copy } from 'lucide-react';
import VariableTextarea from '@/components/VariableTextarea';
import { CANNED_VARIABLES } from '@/lib/variables';

const CannedMessage = base44.entities.CannedMessage;

const TRIGGERS = [
  { value: 'parts_arrived',  label: 'Parts Arrived' },
  { value: 'job_ready',      label: 'Job Ready for Pickup' },
  { value: 'job_received',   label: 'Job Received / Intake' },
  { value: 'custom',         label: 'Custom / Manual' },
];

const VARIABLES = CANNED_VARIABLES;

const EMPTY = { name: '', trigger: 'custom', subject: '', body: '', is_active: true };

export default function CannedMessagesPage() {
  const [messages, setMessages] = useState([]);
  const [isLoading, setIsLoading] = useState(true);
  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState(null);
  const [form, setForm] = useState(EMPTY);
  const [isSaving, setIsSaving] = useState(false);

  useEffect(() => { load(); }, []);

  const load = async () => {
    setIsLoading(true);
    setMessages(await CannedMessage.list('-created_date'));
    setIsLoading(false);
  };

  const openNew = () => { setEditing(null); setForm(EMPTY); setModalOpen(true); };
  const openEdit = (m) => { setEditing(m); setForm({ ...m }); setModalOpen(true); };

  const set = (f, v) => setForm(p => ({ ...p, [f]: v }));

  const insertVar = (key) => set('body', form.body + `{{${key}}}`);

  const handleSave = async () => {
    if (!form.name || !form.body) return;
    setIsSaving(true);
    if (editing) await CannedMessage.update(editing.id, form);
    else await CannedMessage.create(form);
    setIsSaving(false);
    setModalOpen(false);
    load();
  };

  const handleDelete = async (id) => {
    await CannedMessage.delete(id);
    load();
  };

  const triggerLabel = (t) => TRIGGERS.find(x => x.value === t)?.label || t;

  return (
    <div className="p-4 md:p-8 bg-gradient-to-br from-slate-50 to-blue-50 min-h-screen">
      <div className="max-w-4xl mx-auto space-y-6">
        <header className="flex justify-between items-center">
          <div>
            <h1 className="text-3xl font-bold text-slate-900">Canned Messages</h1>
            <p className="text-slate-500 mt-1">Reusable notification templates with dynamic variables.</p>
          </div>
          <Button onClick={openNew} className="gap-2 bg-blue-600 hover:bg-blue-700 text-white">
            <Plus className="w-4 h-4" /> New Template
          </Button>
        </header>

        {/* Variable reference */}
        <Card className="border-0 shadow-sm bg-white/80">
          <CardHeader className="pb-2">
            <CardTitle className="text-sm text-slate-600 font-medium">Available Variables</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="flex flex-wrap gap-2">
              {CANNED_VARIABLES.map(({ key, desc }) => (
                <span key={key} title={desc} className="font-mono text-xs bg-slate-100 text-slate-700 px-2 py-1 rounded cursor-default hover:bg-blue-100 hover:text-blue-800 transition-colors">
                  {`{{${key}}}`}
                </span>
              ))}
            </div>
          </CardContent>
        </Card>

        {/* List */}
        {isLoading ? (
          <div className="space-y-3">{Array(3).fill(0).map((_, i) => <div key={i} className="h-24 bg-white rounded-xl animate-pulse" />)}</div>
        ) : messages.length === 0 ? (
          <div className="text-center py-16 text-slate-400">
            <MessageSquare className="w-10 h-10 mx-auto mb-3 opacity-30" />
            <p>No templates yet. Create your first canned message.</p>
          </div>
        ) : (
          <div className="space-y-3">
            {messages.map(m => (
              <Card key={m.id} className={`border-0 shadow-sm bg-white transition-opacity ${m.is_active ? '' : 'opacity-60'}`}>
                <CardContent className="p-4">
                  <div className="flex items-start justify-between gap-3">
                    <div className="min-w-0 flex-1">
                      <div className="flex items-center gap-2 flex-wrap mb-1">
                        <span className="font-semibold text-slate-800">{m.name}</span>
                        <Badge className="text-xs bg-blue-50 text-blue-700">{triggerLabel(m.trigger)}</Badge>
                        {!m.is_active && <Badge variant="outline" className="text-xs text-slate-400">Inactive</Badge>}
                      </div>
                      {m.subject && <p className="text-xs text-slate-400 mb-1">Subject: {m.subject}</p>}
                      <p className="text-sm text-slate-600 line-clamp-2 font-mono">{m.body}</p>
                    </div>
                    <div className="flex gap-1 shrink-0">
                      <Button size="icon" variant="ghost" className="h-8 w-8" onClick={() => openEdit(m)}>
                        <Edit className="w-3.5 h-3.5" />
                      </Button>
                      <Button size="icon" variant="ghost" className="h-8 w-8 text-red-400 hover:text-red-600" onClick={() => handleDelete(m.id)}>
                        <Trash2 className="w-3.5 h-3.5" />
                      </Button>
                    </div>
                  </div>
                </CardContent>
              </Card>
            ))}
          </div>
        )}
      </div>

      {/* Edit / Create modal */}
      <Dialog open={modalOpen} onOpenChange={setModalOpen}>
        <DialogContent className="sm:max-w-2xl bg-white max-h-[90vh] overflow-y-auto">
          <DialogHeader>
            <DialogTitle>{editing ? 'Edit Template' : 'New Canned Message'}</DialogTitle>
          </DialogHeader>
          <div className="space-y-4 py-2">
            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-1">
                <Label>Template Name</Label>
                <Input value={form.name} onChange={e => set('name', e.target.value)} placeholder="e.g. Parts Arrived Notice" />
              </div>
              <div className="space-y-1">
                <Label>Trigger / Use-case</Label>
                <Select value={form.trigger} onValueChange={v => set('trigger', v)}>
                  <SelectTrigger><SelectValue /></SelectTrigger>
                  <SelectContent>{TRIGGERS.map(t => <SelectItem key={t.value} value={t.value}>{t.label}</SelectItem>)}</SelectContent>
                </Select>
              </div>
            </div>

            <div className="space-y-1">
              <Label>Subject (email, optional)</Label>
              <Input value={form.subject || ''} onChange={e => set('subject', e.target.value)} placeholder="Your repair parts have arrived!" />
            </div>

            <div className="space-y-1">
              <Label>Message Body</Label>
              <VariableTextarea
                value={form.body}
                onChange={e => set('body', e.target.value)}
                variables={CANNED_VARIABLES}
                rows={6}
                dropPosition="down"
                placeholder="Hi {{customer_name}}, great news! The parts for your {{device_model}} have arrived…"
                className="w-full font-mono text-sm border border-slate-200 rounded-md px-3 py-2 resize-none focus:outline-none focus:ring-1 focus:ring-blue-400 bg-white"
              />
              <p className="text-xs text-slate-400">Type <span className="font-mono">{'{{'}</span> to insert a variable, or click one to append.</p>
              <div className="flex flex-wrap gap-1.5 pt-1">
                {CANNED_VARIABLES.map(({ key }) => (
                  <button key={key} onClick={() => insertVar(key)} type="button"
                    className="font-mono text-xs bg-slate-100 hover:bg-blue-100 hover:text-blue-800 text-slate-600 px-2 py-0.5 rounded transition-colors">
                    {`{{${key}}}`}
                  </button>
                ))}
              </div>
            </div>

            <div className="flex items-center gap-3">
              <Switch checked={form.is_active} onCheckedChange={v => set('is_active', v)} />
              <Label>Active (available for sending)</Label>
            </div>
          </div>
          <DialogFooter>
            <DialogClose asChild><Button variant="outline">Cancel</Button></DialogClose>
            <Button onClick={handleSave} disabled={isSaving || !form.name || !form.body} className="bg-blue-600 hover:bg-blue-700 text-white">
              {isSaving ? 'Saving…' : 'Save Template'}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}
```

# #src/pages/CustomerPurchases.jsx
```jsx
import React, { useState, useEffect } from 'react';
import { base44 } from '@/api/base44Client';
import { useCompany } from '@/context/CompanyContext';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Badge } from '@/components/ui/badge';
import { Plus, Search, AlertTriangle, Smartphone, Sparkles } from 'lucide-react';
import { format, formatDistanceToNow } from 'date-fns';
import PurchaseStatusBadge, { PURCHASE_STATUS_CONFIG } from '@/components/purchase/PurchaseStatusBadge';
import PurchaseFormModal from '@/components/purchase/PurchaseFormModal';

const CustomerPurchase = base44.entities.CustomerPurchase;

export default function CustomerPurchasesPage() {
  const { activeCompany } = useCompany();
  const [purchases, setPurchases] = useState([]);
  const [filtered, setFiltered] = useState([]);
  const [search, setSearch] = useState('');
  const [isLoading, setIsLoading] = useState(true);
  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState(null);

  useEffect(() => { load(); }, [activeCompany]);

  const load = async () => {
    if (!activeCompany) return;
    setIsLoading(true);
    const data = await CustomerPurchase.list('-created_date');
    setPurchases(data);
    setFiltered(data);
    setIsLoading(false);
  };

  useEffect(() => {
    const q = search.toLowerCase();
    setFiltered(purchases.filter(p =>
      (p.customer_name || '').toLowerCase().includes(q) ||
      (p.device_model || '').toLowerCase().includes(q) ||
      (p.serial_number || '').toLowerCase().includes(q)
    ));
  }, [search, purchases]);

  const openNew = () => { setEditing(null); setModalOpen(true); };
  const openEdit = (p) => { setEditing(p); setModalOpen(true); };

  const statusCounts = purchases.reduce((acc, p) => { acc[p.status] = (acc[p.status] || 0) + 1; return acc; }, {});
  const lostGoodsCount = purchases.filter(p => p.is_lost_goods).length;

  return (
    <div className="p-4 md:p-8 bg-gradient-to-br from-slate-50 to-blue-50 min-h-screen">
      <div className="max-w-6xl mx-auto space-y-6">
        <header className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4">
          <div>
            <h1 className="text-3xl font-bold text-slate-900">Customer Purchases</h1>
            <p className="text-slate-500 mt-1">Trade-in assessments and device buybacks.</p>
          </div>
          <Button onClick={openNew} className="gap-2 bg-blue-600 hover:bg-blue-700 text-white">
            <Plus className="w-4 h-4" /> New Trade-In
          </Button>
        </header>

        {/* Summary chips */}
        <div className="flex flex-wrap gap-2">
          {Object.entries(PURCHASE_STATUS_CONFIG).map(([s, cfg]) => (
            <span key={s} className={`px-3 py-1 rounded-full text-xs font-semibold ${cfg.color}`}>
              {cfg.label}: {statusCounts[s] || 0}
            </span>
          ))}
          {lostGoodsCount > 0 && (
            <span className="px-3 py-1 rounded-full text-xs font-semibold bg-amber-100 text-amber-800 flex items-center gap-1">
              <AlertTriangle className="w-3 h-3" /> Lost Goods: {lostGoodsCount}
            </span>
          )}
        </div>

        {/* Search */}
        <div className="relative">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-slate-400" />
          <Input placeholder="Search by customer, device, or serial…" value={search} onChange={e => setSearch(e.target.value)} className="pl-9" />
        </div>

        {/* Table */}
        <div className="bg-white rounded-xl shadow-sm border border-slate-100 overflow-hidden">
          <table className="w-full text-sm">
            <thead>
              <tr className="border-b border-slate-100 text-slate-500">
                <th className="text-left px-4 py-3 font-medium">Customer</th>
                <th className="text-left px-4 py-3 font-medium">Device</th>
                <th className="text-left px-4 py-3 font-medium hidden sm:table-cell">Serial</th>
                <th className="text-right px-4 py-3 font-medium">Offer</th>
                <th className="text-left px-4 py-3 font-medium">Status</th>
                <th className="px-4 py-3"></th>
              </tr>
            </thead>
            <tbody>
              {isLoading ? (
                Array(4).fill(0).map((_, i) => (
                  <tr key={i} className="border-b border-slate-50">
                    {Array(6).fill(0).map((_, j) => <td key={j} className="px-4 py-3"><div className="h-4 bg-slate-100 rounded animate-pulse w-24" /></td>)}
                  </tr>
                ))
              ) : filtered.length === 0 ? (
                <tr><td colSpan={6} className="text-center py-12 text-slate-400">
                  <Smartphone className="w-10 h-10 mx-auto mb-3 opacity-40" />
                  No trade-ins yet. Create one to start assessing devices.
                </td></tr>
              ) : (
                filtered.map(p => (
                  <tr key={p.id} className="border-b border-slate-50 hover:bg-slate-50 cursor-pointer" onClick={() => openEdit(p)}>
                    <td className="px-4 py-3">
                      <p className="font-medium text-slate-800">{p.customer_name || '—'}</p>
                      <p className="text-xs text-slate-400">{p.customer_contact || ''}</p>
                    </td>
                    <td className="px-4 py-3">
                      <p className="font-medium text-slate-800">{p.device_model || '—'}</p>
                      <p className="text-xs text-slate-400">{p.brand} {p.device_type}</p>
                    </td>
                    <td className="px-4 py-3 hidden sm:table-cell font-mono text-xs text-slate-500">{p.serial_number || '—'}</td>
                    <td className="px-4 py-3 text-right">
                      <p className={`font-medium ${p.is_lost_goods ? 'text-amber-600' : 'text-slate-700'}`}>
                        {p.offer_price == null ? '—' : `€${Number(p.offer_price).toFixed(0)}`}
                      </p>
                      {p.ai_parsed && <Sparkles className="w-3 h-3 text-purple-400 inline ml-1" />}
                    </td>
                    <td className="px-4 py-3"><PurchaseStatusBadge status={p.status} /></td>
                    <td className="px-4 py-3 text-slate-400 text-xs">
                      {formatDistanceToNow(new Date(p.created_date), { addSuffix: true })}
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>

      <PurchaseFormModal
        isOpen={modalOpen}
        purchase={editing}
        onClose={() => setModalOpen(false)}
        onSave={() => { setModalOpen(false); load(); }}
      />
    </div>
  );
}
```

# #src/pages/Settings.jsx
```jsx
import React from 'react';
import SupplierManager from '@/components/settings/SupplierManager';
import { Settings as SettingsIcon } from 'lucide-react';

export default function SettingsPage() {
  return (
    <div className="p-4 md:p-8 bg-gradient-to-br from-slate-50 to-blue-50 min-h-screen">
      <div className="max-w-4xl mx-auto space-y-6">
        <header className="flex items-center gap-3">
          <div className="p-2.5 rounded-xl bg-blue-600 text-white">
            <SettingsIcon className="w-5 h-5" />
          </div>
          <div>
            <h1 className="text-3xl font-bold text-slate-900">Settings</h1>
            <p className="text-slate-500 mt-1">Manage suppliers and shop configuration.</p>
          </div>
        </header>

        <SupplierManager />
      </div>
    </div>
  );
}
``