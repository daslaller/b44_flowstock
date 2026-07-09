# RepairX — Verbatim Source · Components (part 1 of 2)

> Each block is the exact contents of the file at the heading path. Recreate by writing each block back to its path. Shared components + kanban + inventory continue here; repair/po/purchase/settings/dashboard are in `BACKUP-Source-2b-Components.md`.

# #src/components/InlineEditField.jsx
```jsx
import React, { useState, useRef, useEffect } from 'react';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';
import { Check, X } from 'lucide-react';

export default function InlineEditField({ value, onSave, type = 'text', placeholder = '—', display, className, multiline }) {
  const [editing, setEditing] = useState(false);
  const [draft, setDraft] = useState(value ?? '');
  const ref = useRef(null);

  useEffect(() => { setDraft(value ?? ''); }, [value]);
  useEffect(() => { if (editing && ref.current) ref.current.focus(); }, [editing]);

  const commit = () => {
    setEditing(false);
    if ((draft ?? '') !== (value ?? '')) onSave(draft);
  };
  const cancel = () => { setDraft(value ?? ''); setEditing(false); };

  if (editing) {
    if (multiline) {
      return (
        <div className="space-y-1">
          <Textarea
            ref={ref}
            value={draft ?? ''}
            onChange={e => setDraft(e.target.value)}
            rows={3}
            onKeyDown={e => { if (e.key === 'Enter' && e.metaKey) commit(); if (e.key === 'Escape') cancel(); }}
            className="text-sm"
          />
          <div className="flex gap-2">
            <button type="button" onClick={commit} className="text-blue-600 hover:text-blue-700"><Check className="w-4 h-4" /></button>
            <button type="button" onClick={cancel} className="text-slate-400 hover:text-slate-600"><X className="w-4 h-4" /></button>
          </div>
        </div>
      );
    }
    return (
      <Input
        ref={ref}
        type={type}
        value={draft ?? ''}
        onChange={e => setDraft(e.target.value)}
        onKeyDown={e => { if (e.key === 'Enter') commit(); if (e.key === 'Escape') cancel(); }}
        onBlur={commit}
        className={`h-8 text-sm ${className}`}
      />
    );
  }

  return (
    <span
      onClick={() => setEditing(true)}
      className={`cursor-text rounded hover:bg-slate-50 px-1 -mx-1 transition-colors ${multiline ? 'block whitespace-pre-wrap' : ''} ${className}`}
    >
      {display ? display(value) : (value ? value : <span className="text-slate-400 italic">{placeholder}</span>)}
    </span>
  );
}
```

# #src/components/VariableTextarea.jsx
```jsx
import React, { useState, useRef } from 'react';

export default function VariableTextarea({
  value, onChange, onKeyDown, variables, placeholder, rows = 4, className, id, inputRef, dropPosition = 'up',
}) {
  const innerRef = useRef(null);
  const ref = inputRef || innerRef;
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState('');
  const [start, setStart] = useState(null);
  const [active, setActive] = useState(0);

  const detect = (val, cursor) => {
    const upTo = val.slice(0, cursor);
    const m = upTo.match(/\{\{(\w*)$/);
    if (m) {
      setQuery(m[1]);
      setStart(cursor - m[0].length);
      setOpen(true);
      setActive(0);
    } else {
      setOpen(false);
    }
  };

  const handleChange = (e) => {
    onChange(e);
    detect(e.target.value, e.target.selectionStart);
  };

  const insertVar = (key) => {
    const before = value.slice(0, start);
    const after = value.slice(start + 2 + query.length);
    const insert = `{{${key}}}`;
    const newVal = before + insert + ' ' + after;
    const newCursor = before.length + insert.length + 1;
    setOpen(false);
    onChange({ target: { value: newVal, selectionStart: newCursor, selectionEnd: newCursor } });
    setTimeout(() => {
      if (ref.current) { ref.current.focus(); ref.current.setSelectionRange(newCursor, newCursor); }
    }, 0);
  };

  const filtered = variables.filter(v =>
    v.key.toLowerCase().includes(query.toLowerCase()) ||
    (v.label || '').toLowerCase().includes(query.toLowerCase())
  );

  const handleKeyDown = (e) => {
    if (open && filtered.length) {
      if (e.key === 'ArrowDown') { e.preventDefault(); setActive(a => (a + 1) % filtered.length); return; }
      if (e.key === 'ArrowUp') { e.preventDefault(); setActive(a => (a - 1 + filtered.length) % filtered.length); return; }
      if ((e.key === 'Enter' || e.key === 'Tab') && !e.metaKey && !e.ctrlKey) { e.preventDefault(); insertVar(filtered[active].key); return; }
      if (e.key === 'Escape') { setOpen(false); return; }
    }
    onKeyDown && onKeyDown(e);
  };

  const dropClass = dropPosition === 'down' ? 'top-full mt-1' : 'bottom-full mb-1';

  return (
    <div className="relative">
      <textarea
        ref={ref}
        id={id}
        value={value}
        onChange={handleChange}
        onKeyDown={handleKeyDown}
        rows={rows}
        placeholder={placeholder}
        className={className}
      />
      {open && filtered.length > 0 && (
        <div className={`absolute z-50 ${dropClass} left-0 w-72 bg-white border border-slate-200 rounded-lg shadow-lg overflow-hidden`}>
          <div className="px-2 py-1.5 bg-slate-50 border-b border-slate-100 text-xs text-slate-500 font-medium">Insert variable</div>
          <ul className="max-h-44 overflow-y-auto">
            {filtered.map((v, i) => (
              <li
                key={v.key}
                onMouseDown={(e) => { e.preventDefault(); insertVar(v.key); }}
                className={`px-3 py-2 cursor-pointer flex items-center justify-between gap-2 text-sm ${i === active ? 'bg-blue-50' : 'hover:bg-slate-50'}`}
              >
                <span className="text-slate-700">{v.label}</span>
                <span className="font-mono text-xs text-slate-400">{`{{${v.key}}}`}</span>
              </li>
            ))}
          </ul>
        </div>
      )}
    </div>
  );
}
```

# #src/components/UserNotRegisteredError.jsx
```jsx
import React from 'react';

const UserNotRegisteredError = () => {
  return (
    <div className="flex flex-col items-center justify-center min-h-screen bg-gradient-to-b from-white to-slate-50">
      <div className="max-w-md w-full p-8 bg-white rounded-lg shadow-lg border border-slate-100">
        <div className="text-center">
          <div className="inline-flex items-center justify-center w-16 h-16 mb-6 rounded-full bg-orange-100">
            <svg className="w-8 h-8 text-orange-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z" />
            </svg>
          </div>
          <h1 className="text-3xl font-bold text-slate-900 mb-4">Access Restricted</h1>
          <p className="text-slate-600 mb-8">
            You are not registered to use this application. Please contact the app administrator to request access.
          </p>
          <div className="p-4 bg-slate-50 rounded-md text-sm text-slate-600">
            <p>If you believe this is an error, you can:</p>
            <ul className="list-disc list-inside mt-2 space-y-1">
              <li>Verify you are logged in with the correct account</li>
              <li>Contact the app administrator for access</li>
              <li>Try logging out and back in again</li>
            </ul>
          </div>
        </div>
      </div>
    </div>
  );
};

export default UserNotRegisteredError;
```

# #src/components/kanban/KanbanColumn.jsx
```jsx
import React from 'react';
import { Droppable } from '@hello-pangea/dnd';
import { Plus } from 'lucide-react';
import KanbanCard from './KanbanCard';
import { Skeleton } from '@/components/ui/skeleton';

export default function KanbanColumn({ columnId, title, tickets, onCardClick, onAddCard, onDeleteCard, headerColor, isLoading }) {
  return (
    <div className="flex flex-col bg-slate-100/70 rounded-xl min-w-[220px] w-56 flex-shrink-0">
      <div className={`px-3 py-2.5 rounded-t-xl ${headerColor} flex justify-between items-center`}>
        <h2 className="font-semibold text-slate-800 text-sm">{title}</h2>
        <span className="text-xs font-semibold text-slate-600 bg-white/60 rounded-full px-2 py-0.5">
          {tickets.length}
        </span>
      </div>

      <Droppable droppableId={columnId}>
        {(provided, snapshot) => (
          <div
            ref={provided.innerRef}
            {...provided.droppableProps}
            className={`flex-1 p-2 overflow-y-auto transition-colors duration-150 min-h-[80px] ${snapshot.isDraggingOver ? 'bg-blue-100/60' : ''}`}
          >
            {isLoading ? (
              <div className="space-y-2 pt-1">
                <Skeleton className="h-20 w-full" />
                <Skeleton className="h-24 w-full" />
              </div>
            ) : (
              tickets.map((ticket, index) => (
                <KanbanCard
                  key={ticket.id}
                  ticket={ticket}
                  index={index}
                  onClick={() => onCardClick(ticket)}
                  onDelete={onDeleteCard}
                />
              ))
            )}
            {provided.placeholder}
          </div>
        )}
      </Droppable>

      <div className="p-2 border-t border-slate-200">
        <button
          onClick={onAddCard}
          className="w-full flex items-center justify-center gap-1.5 text-slate-400 hover:text-slate-700 hover:bg-slate-200/80 transition-colors p-1.5 rounded-lg text-xs font-medium"
        >
          <Plus className="w-3.5 h-3.5" />
          Add card
        </button>
      </div>
    </div>
  );
}
```

# #src/components/kanban/KanbanCard.jsx
```jsx
import React from 'react';
import { Draggable } from '@hello-pangea/dnd';
import { Badge } from '@/components/ui/badge';
import { ChevronsUp, ArrowUp, ArrowDown, Minus, Package, Trash2 } from 'lucide-react';

const priorityBorder = {
  low:    'border-green-400',
  medium: 'border-yellow-400',
  high:   'border-orange-400',
  urgent: 'border-red-500',
};

const priorityIcon = {
  low:    <ArrowDown className="w-3.5 h-3.5 text-green-500" />,
  medium: <Minus className="w-3.5 h-3.5 text-yellow-500" />,
  high:   <ArrowUp className="w-3.5 h-3.5 text-orange-500" />,
  urgent: <ChevronsUp className="w-3.5 h-3.5 text-red-500" />,
};

const deviceColors = {
  phone:   'bg-blue-100 text-blue-700',
  laptop:  'bg-indigo-100 text-indigo-700',
  tablet:  'bg-purple-100 text-purple-700',
  desktop: 'bg-green-100 text-green-700',
};

export default function KanbanCard({ ticket: job, index, onClick, onDelete }) {
  const border = priorityBorder[job.priority] || 'border-slate-300';
  const lineItemCount = (job.line_items || []).length;
  const deviceKey = (job.device_type || '').toLowerCase();
  const deviceColor = deviceColors[deviceKey] || 'bg-slate-100 text-slate-600';

  return (
    <Draggable draggableId={job.id} index={index}>
      {(provided, snapshot) => (
        <div
          ref={provided.innerRef}
          {...provided.draggableProps}
          {...provided.dragHandleProps}
          onClick={onClick}
          className={`group bg-white rounded-lg p-3 mb-2 shadow-sm hover:shadow-md transition-shadow border-l-4 cursor-pointer ${border} ${snapshot.isDragging ? 'shadow-xl scale-105 rotate-1' : ''}`}
        >
          <div className="flex items-start justify-between gap-1 mb-1">
            <p className="font-semibold text-slate-800 text-sm leading-snug flex-1">{job.title}</p>
            {onDelete && (
              <button
                onClick={(e) => { e.stopPropagation(); onDelete(job.id); }}
                className="opacity-0 group-hover:opacity-100 transition-opacity text-slate-300 hover:text-red-400 flex-shrink-0 p-0.5"
              >
                <Trash2 className="w-3.5 h-3.5" />
              </button>
            )}
          </div>
          {job.customer_name && <p className="text-xs text-slate-500 mb-2">{job.customer_name}</p>}

          <div className="flex flex-wrap gap-1 mb-2">
            {job.device_type && (
              <Badge className={`${deviceColor} text-xs`}>{job.device_type}</Badge>
            )}
            {(job.tags || []).map(tag => (
              <Badge key={tag} variant="secondary" className="text-xs">{tag}</Badge>
            ))}
          </div>

          <div className="flex justify-between items-center text-slate-400">
            <div className="flex items-center gap-2 text-xs">
              {lineItemCount > 0 && (
                <span className="flex items-center gap-0.5">
                  <Package className="w-3 h-3" /> {lineItemCount}
                </span>
              )}
              {job.estimated_duration_minutes > 0 && (
                <span>{job.estimated_duration_minutes}m</span>
              )}
            </div>
            <div className="flex items-center gap-1.5">
              {priorityIcon[job.priority]}
              {job.assignee && (
                <div className="w-5 h-5 rounded-full bg-gradient-to-br from-blue-400 to-purple-500 flex items-center justify-center text-white text-xs font-bold">
                  {job.assignee[0].toUpperCase()}
                </div>
              )}
            </div>
          </div>
        </div>
      )}
    </Draggable>
  );
}
```

# #src/components/kanban/RepairJobFormModal.jsx
```jsx
import React, { useState, useEffect } from 'react';
import { base44 } from '@/api/base44Client';
import {
  Dialog, DialogContent, DialogHeader, DialogTitle, DialogFooter, DialogClose,
} from '@/components/ui/dialog';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';
import { Label } from '@/components/ui/label';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';

const RepairJob = base44.entities.RepairJob;

const STATUSES = [
  { value: 'intake',        label: 'Intake' },
  { value: 'diagnosis',     label: 'Diagnosis' },
  { value: 'waiting_parts', label: 'Waiting Parts' },
  { value: 'in_repair',     label: 'In Repair' },
  { value: 'quality_check', label: 'Quality Check' },
  { value: 'ready',         label: 'Ready' },
  { value: 'collected',     label: 'Collected' },
  { value: 'cancelled',     label: 'Cancelled' },
];

const PRIORITIES = ['low', 'medium', 'high', 'urgent'];

const EMPTY = {
  title: '',
  customer_name: '',
  customer_contact: '',
  device_type: '',
  device_model: '',
  issue_description: '',
  status: 'intake',
  priority: 'medium',
  assignee: '',
  notes: '',
};

export default function RepairJobFormModal({ isOpen, onClose, onSave, defaultStatus = 'intake' }) {
  const [form, setForm] = useState({ ...EMPTY, status: defaultStatus });
  const [isSaving, setIsSaving] = useState(false);

  useEffect(() => {
    if (isOpen) setForm({ ...EMPTY, status: defaultStatus });
  }, [isOpen, defaultStatus]);

  const set = (field, value) => setForm(prev => ({ ...prev, [field]: value }));

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!form.title.trim()) return;
    setIsSaving(true);
    await RepairJob.create(form);
    setIsSaving(false);
    onSave();
  };

  return (
    <Dialog open={isOpen} onOpenChange={onClose}>
      <DialogContent className="sm:max-w-xl bg-white">
        <DialogHeader>
          <DialogTitle className="text-xl font-bold text-slate-800">New Repair Job</DialogTitle>
        </DialogHeader>

        <form onSubmit={handleSubmit} className="space-y-4 py-2">
          <div className="space-y-1">
            <Label>Job Title / Summary <span className="text-red-500">*</span></Label>
            <Input value={form.title} onChange={e => set('title', e.target.value)} placeholder="e.g. iPhone 13 screen replacement" required />
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div className="space-y-1">
              <Label>Customer Name</Label>
              <Input value={form.customer_name} onChange={e => set('customer_name', e.target.value)} placeholder="John Doe" />
            </div>
            <div className="space-y-1">
              <Label>Contact (phone / email)</Label>
              <Input value={form.customer_contact} onChange={e => set('customer_contact', e.target.value)} placeholder="+1 555 000 0000" />
            </div>
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div className="space-y-1">
              <Label>Device Type</Label>
              <Input value={form.device_type} onChange={e => set('device_type', e.target.value)} placeholder="Phone, Laptop…" />
            </div>
            <div className="space-y-1">
              <Label>Device Model</Label>
              <Input value={form.device_model} onChange={e => set('device_model', e.target.value)} placeholder="iPhone 13 Pro" />
            </div>
          </div>

          <div className="space-y-1">
            <Label>Issue Description</Label>
            <Textarea value={form.issue_description} onChange={e => set('issue_description', e.target.value)} rows={3} placeholder="Describe the fault…" />
          </div>

          <div className="grid grid-cols-3 gap-4">
            <div className="space-y-1">
              <Label>Status</Label>
              <Select value={form.status} onValueChange={v => set('status', v)}>
                <SelectTrigger><SelectValue /></SelectTrigger>
                <SelectContent>{STATUSES.map(s => <SelectItem key={s.value} value={s.value}>{s.label}</SelectItem>)}</SelectContent>
              </Select>
            </div>
            <div className="space-y-1">
              <Label>Priority</Label>
              <Select value={form.priority} onValueChange={v => set('priority', v)}>
                <SelectTrigger><SelectValue /></SelectTrigger>
                <SelectContent>{PRIORITIES.map(p => <SelectItem key={p} value={p}>{p.charAt(0).toUpperCase() + p.slice(1)}</SelectItem>)}</SelectContent>
              </Select>
            </div>
            <div className="space-y-1">
              <Label>Assignee (email)</Label>
              <Input value={form.assignee} onChange={e => set('assignee', e.target.value)} placeholder="tech@shop.com" />
            </div>
          </div>

          <div className="space-y-1">
            <Label>Internal Notes</Label>
            <Textarea value={form.notes} onChange={e => set('notes', e.target.value)} rows={2} placeholder="Visible to technicians only…" />
          </div>
        </form>

        <DialogFooter>
          <DialogClose asChild><Button variant="outline">Cancel</Button></DialogClose>
          <Button onClick={handleSubmit} disabled={isSaving || !form.title.trim()} className="bg-blue-600 hover:bg-blue-700 text-white">
            {isSaving ? 'Creating…' : 'Create Job'}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
```

# #src/components/inventory/InventoryList.jsx
```jsx
import React, { useState } from 'react';
import { Card, CardContent, CardFooter, CardHeader, CardTitle } from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { Edit, Package, AlertTriangle, CheckCircle, Tag } from 'lucide-react';
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogDescription } from '@/components/ui/dialog';
import SerialNumberManager from './SerialNumberManager';

const categoryColors = {
  electronics: "bg-blue-100 text-blue-800",
  office_supplies: "bg-purple-100 text-purple-800",
  tools: "bg-gray-100 text-gray-800",
  consumables: "bg-yellow-100 text-yellow-800",
  spare_parts: "bg-red-100 text-red-800",
  software: "bg-green-100 text-green-800",
  other: "bg-slate-100 text-slate-800"
};

const TYPE_COLORS = {
  part: "bg-blue-100 text-blue-700",
  service: "bg-purple-100 text-purple-700",
  repair: "bg-orange-100 text-orange-700",
};

const ItemCard = ({ item, onEdit, onDataChange }) => {
  const [isSerialManagerOpen, setIsSerialManagerOpen] = useState(false);
  const isLowStock = (item.current_stock || 0) <= (item.min_stock_level || 0);
  const isPart = item.item_type === 'part';

  return (
    <>
      <Card className="flex flex-col h-full bg-white/80 backdrop-blur-sm shadow-md hover:shadow-xl transition-all duration-300">
        <CardHeader>
          <div className="flex justify-between items-start gap-4">
            <div className="min-w-0">
              <CardTitle className="text-lg">{item.name}</CardTitle>
              <p className="text-sm text-slate-500">{item.sku}</p>
            </div>
            {isPart ? (
              <Badge variant={isLowStock ? "destructive" : "secondary"} className="whitespace-nowrap flex items-center gap-1">
                {isLowStock ? <AlertTriangle className="w-3 h-3" /> : <CheckCircle className="w-3 h-3" />}
                {item.current_stock || 0} in stock
              </Badge>
            ) : (
              <Badge className={`whitespace-nowrap ${TYPE_COLORS[item.item_type]}`}>{item.item_type}</Badge>
            )}
          </div>
        </CardHeader>
        <CardContent className="flex-grow space-y-4">
          <div className="flex items-center gap-2 flex-wrap">
            <Badge className={`${TYPE_COLORS[item.item_type] || TYPE_COLORS.part} text-xs capitalize`}>{item.item_type || 'part'}</Badge>
            {item.item_type === 'repair' && (item.part_price_share != null || item.service_price_share != null) && (
              <span className="text-xs text-slate-500">Part ${(item.part_price_share||0).toFixed(2)} · Svc ${(item.service_price_share||0).toFixed(2)}</span>
            )}
            <Badge className={`${categoryColors[item.category] || categoryColors.other} text-xs`}>{item.category || 'other'}</Badge>
          </div>
          <p className="text-sm text-slate-600 line-clamp-2">{item.description}</p>
        </CardContent>
        <CardFooter className="flex justify-between items-center">
          <div className="font-semibold text-lg">
            ${(item.sale_price || 0).toFixed(2)}
          </div>
          <div className="flex gap-2">
            {isPart && (
              <Button variant="outline" size="sm" onClick={() => setIsSerialManagerOpen(true)}>Serials</Button>
            )}
            <Button size="sm" onClick={() => onEdit(item)}><Edit className="w-4 h-4 mr-2" />Edit</Button>
          </div>
        </CardFooter>
      </Card>
      {isPart && (
        <Dialog open={isSerialManagerOpen} onOpenChange={setIsSerialManagerOpen}>
          <DialogContent className="max-w-2xl">
            <DialogHeader>
              <DialogTitle>Manage Serial Numbers for {item.name}</DialogTitle>
              <DialogDescription>
                Add or auto-generate serial numbers to update stock automatically. Current stock: {item.current_stock || 0}.
              </DialogDescription>
            </DialogHeader>
            <SerialNumberManager item={item} onSerialsChange={onDataChange} />
          </DialogContent>
        </Dialog>
      )}
    </>
  );
};

export default function InventoryList({ items, onEdit, onDataChange, viewMode }) {
  if (!items || items.length === 0) {
    return (
      <div className="text-center py-20 text-slate-500">
        <Package className="mx-auto h-16 w-16 text-slate-400" />
        <p className="mt-4 text-lg font-medium">No inventory items found.</p>
        <p className="text-sm">Click "Add New Item" to get started.</p>
      </div>
    );
  }

  if (viewMode === 'list') {
    return <div className="text-center p-8 bg-slate-100 rounded-lg">List view coming soon!</div>;
  }

  return (
    <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-6">
      {items.map(item => (
        <ItemCard key={item.id} item={item} onEdit={onEdit} onDataChange={onDataChange} />
      ))}
    </div>
  );
}
```

# #src/components/inventory/ItemForm.jsx
```jsx
import React, { useState, useEffect } from 'react';
import { InventoryItem, SerialNumber } from '@/entities/all';
import { base44 } from '@/api/base44Client';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Textarea } from '@/components/ui/textarea';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import { AlertCircle, Sparkles, Loader2 } from 'lucide-react';

const categories = ["electronics", "office_supplies", "tools", "consumables", "spare_parts", "software", "other"];

const TYPE_LABELS = { part: 'Part', service: 'Service', repair: 'Repair Bundle' };

const buildSerial = (sku, seq) => {
  const base = (sku || 'ITEM').toUpperCase().replace(/[^A-Z0-9]/g, '').slice(0, 6) || 'ITEM';
  return `${base}-${String(seq).padStart(4, '0')}`;
};

export default function ItemForm({ item, onSave }) {
  const [formData, setFormData] = useState({});
  const [isLoading, setIsLoading] = useState(false);
  const [isSplitting, setIsSplitting] = useState(false);
  const [parts, setParts] = useState([]);
  const [services, setServices] = useState([]);
  const [splitError, setSplitError] = useState('');

  useEffect(() => {
    setFormData(item || {
      name: '', sku: '', item_type: 'part', category: 'other',
      current_stock: 0, min_stock_level: 10, unit_cost: 0, sale_price: 0,
      serial_mode: 'auto', requires_serial: true,
    });
  }, [item]);

  useEffect(() => {
    InventoryItem.list().then(all => {
      setParts(all.filter(i => i.item_type === 'part'));
      setServices(all.filter(i => i.item_type === 'service'));
    });
  }, []);

  const isPart = formData.item_type === 'part';
  const isService = formData.item_type === 'service';
  const isRepair = formData.item_type === 'repair';

  const handleChange = (field, value) => setFormData(prev => ({ ...prev, [field]: value }));

  const handleTypeChange = (type) => {
    const updates = { item_type: type };
    if (type === 'part') updates.requires_serial = true;
    if (type !== 'part') { updates.requires_serial = false; updates.current_stock = 0; }
    setFormData(prev => ({ ...prev, ...updates }));
  };

  const autoGenerateSerials = async (itemId, count, sku) => {
    const toCreate = Array.from({ length: count }, (_, i) => ({
      serial_number: buildSerial(sku, i + 1),
      inventory_item_id: itemId,
      status: 'in_stock',
      custom_serial: false,
    }));
    await SerialNumber.bulkCreate(toCreate);
  };

  const handleAISplit = async () => {
    const part = parts.find(p => p.id === formData.component_part_id);
    const service = services.find(s => s.id === formData.component_service_id);
    const total = Number(formData.sale_price) || 0;
    if (!part || !service) { setSplitError('Select a part and a service first.'); return; }
    if (total <= 0) { setSplitError('Enter a bundle sale price first.'); return; }
    setSplitError('');
    setIsSplitting(true);
    try {
      const res = await base44.integrations.Core.InvokeLLM({
        prompt: `You are splitting a repair bundle total price between a part and a service. Part: "${part.name}" (typical unit cost $${part.unit_cost || 0}). Service: "${service.name}" (typical unit cost $${service.unit_cost || 0}). Bundle total: $${total}. Return a JSON object with part_price_share and service_price_share (both >= 0) that sum exactly to ${total}.`,
        response_json_schema: {
          type: 'object',
          properties: { part_price_share: { type: 'number' }, service_price_share: { type: 'number' } },
        },
      });
      handleChange('part_price_share', Number(res.part_price_share) || 0);
      handleChange('service_price_share', Number(res.service_price_share) || 0);
    } catch (e) {
      const pc = part.unit_cost || 0, sc = service.unit_cost || 0, sum = pc + sc;
      if (sum > 0) {
        handleChange('part_price_share', +(total * pc / sum).toFixed(2));
        handleChange('service_price_share', +(total * sc / sum).toFixed(2));
      } else {
        handleChange('part_price_share', +(total / 2).toFixed(2));
        handleChange('service_price_share', +(total / 2).toFixed(2));
      }
    }
    setIsSplitting(false);
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (isRepair && (!formData.component_part_id || !formData.component_service_id)) {
      setSplitError('A Repair Bundle requires a linked Part and Service.');
      return;
    }
    setIsLoading(true);
    try {
      const data = { ...formData };
      data.requires_serial = isPart;
      if (!isPart) data.current_stock = 0;

      ['current_stock', 'min_stock_level', 'unit_cost', 'sale_price', 'part_price_share', 'service_price_share']
        .forEach(k => { if (data[k] !== undefined) data[k] = parseFloat(data[k]) || 0; });

      const wasPart = item && item.item_type === 'part';
      const isTogglingToPart = item && item.item_type !== 'part' && data.item_type === 'part';
      const isTogglingOffPart = wasPart && data.item_type !== 'part';

      if (isTogglingOffPart) {
        const existing = await SerialNumber.filter({ inventory_item_id: item.id });
        for (const s of existing) await SerialNumber.delete(s.id);
        data.current_stock = 0;
      }

      if (item && item.id) {
        await InventoryItem.update(item.id, data);
        if (isTogglingToPart && data.serial_mode === 'auto' && (item.current_stock || 0) > 0) {
          await autoGenerateSerials(item.id, item.current_stock, data.sku);
        }
      } else {
        const created = await InventoryItem.create(data);
        if (isPart && data.serial_mode === 'auto' && (data.current_stock || 0) > 0) {
          await autoGenerateSerials(created.id, data.current_stock, data.sku);
        }
      }
      onSave();
    } catch (error) {
      console.error('Error saving item:', error);
    }
    setIsLoading(false);
  };

  return (
    <form onSubmit={handleSubmit} className="space-y-6 pt-4">
      <div className="space-y-2">
        <Label>Item Type</Label>
        <div className="grid grid-cols-3 gap-2">
          {['part', 'service', 'repair'].map(t => (
            <button
              key={t}
              type="button"
              onClick={() => handleTypeChange(t)}
              className={`px-3 py-2 rounded-lg text-sm font-medium transition-colors ${formData.item_type === t ? 'bg-blue-600 text-white' : 'bg-slate-100 text-slate-600 hover:bg-slate-200'}`}
            >
              {TYPE_LABELS[t]}
            </button>
          ))}
        </div>
        <p className="text-xs text-slate-500">
          {isPart && 'Physical part — always serialized, stock managed via serial numbers.'}
          {isService && 'Labor service — no stock or serial tracking.'}
          {isRepair && 'Composite bundle — links a Part + Service with a price split.'}
        </p>
      </div>

      <div className="space-y-2">
        <Label htmlFor="name">Item Name</Label>
        <Input id="name" value={formData.name || ''} onChange={(e) => handleChange('name', e.target.value)} required />
      </div>
      <div className="grid grid-cols-2 gap-4">
        <div className="space-y-2">
          <Label htmlFor="sku">SKU</Label>
          <Input id="sku" value={formData.sku || ''} onChange={(e) => handleChange('sku', e.target.value)} required />
        </div>
        <div className="space-y-2">
          <Label htmlFor="category">Category</Label>
          <Select value={formData.category} onValueChange={(v) => handleChange('category', v)}>
            <SelectTrigger><SelectValue /></SelectTrigger>
            <SelectContent>{categories.map(c => <SelectItem key={c} value={c}>{c}</SelectItem>)}</SelectContent>
          </Select>
        </div>
      </div>
      <div className="space-y-2">
        <Label htmlFor="description">Description</Label>
        <Textarea id="description" value={formData.description || ''} onChange={(e) => handleChange('description', e.target.value)} />
      </div>

      {isPart && (
        <div className="grid grid-cols-2 gap-4">
          <div className="space-y-2">
            <Label htmlFor="serial_mode">Serial Mode</Label>
            <Select value={formData.serial_mode || 'auto'} onValueChange={(v) => handleChange('serial_mode', v)}>
              <SelectTrigger><SelectValue /></SelectTrigger>
              <SelectContent>
                <SelectItem value="auto">Auto-generate</SelectItem>
                <SelectItem value="manual">Manual entry</SelectItem>
              </SelectContent>
            </Select>
            <p className="text-xs text-slate-500">
              {formData.serial_mode === 'auto'
                ? 'Serials auto-generated from SKU on stock add.'
                : 'You enter each serial manually in the Serials manager.'}
            </p>
          </div>
          <div className="space-y-2">
            <Label htmlFor="current_stock">Current Stock</Label>
            <Input id="current_stock" type="number" value={formData.current_stock || 0}
              onChange={(e) => handleChange('current_stock', e.target.value)}
              disabled={!!item} readOnly={!!item} />
            <p className="text-xs text-slate-500 flex items-center gap-1">
              <AlertCircle className="w-3 h-3" />
              {item ? 'Managed via serials.' : 'Initial quantity — auto-generates this many serials on save (auto mode).'}
            </p>
          </div>
        </div>
      )}

      {isService && (
        <div className="grid grid-cols-2 gap-4">
          <div className="space-y-2">
            <Label htmlFor="service_duration">Typical Duration (min)</Label>
            <Input id="service_duration" type="number" value={formData.estimated_duration_minutes || ''}
              onChange={(e) => handleChange('estimated_duration_minutes', e.target.value)} placeholder="e.g. 45" />
          </div>
          <div className="space-y-2">
            <Label htmlFor="service_price">Service Price ($)</Label>
            <Input id="service_price" type="number" step="0.01" value={formData.sale_price || 0}
              onChange={(e) => handleChange('sale_price', e.target.value)} />
          </div>
        </div>
      )}

      {isRepair && (
        <div className="space-y-4 rounded-lg border border-slate-200 p-4 bg-slate-50">
          <div className="grid grid-cols-2 gap-4">
            <div className="space-y-2">
              <Label>Linked Part</Label>
              <Select value={formData.component_part_id || ''} onValueChange={(v) => handleChange('component_part_id', v)}>
                <SelectTrigger><SelectValue placeholder="Select part…" /></SelectTrigger>
                <SelectContent>
                  {parts.map(p => <SelectItem key={p.id} value={p.id}>{p.name}</SelectItem>)}
                </SelectContent>
              </Select>
            </div>
            <div className="space-y-2">
              <Label>Linked Service</Label>
              <Select value={formData.component_service_id || ''} onValueChange={(v) => handleChange('component_service_id', v)}>
                <SelectTrigger><SelectValue placeholder="Select service…" /></SelectTrigger>
                <SelectContent>
                  {services.map(s => <SelectItem key={s.id} value={s.id}>{s.name}</SelectItem>)}
                </SelectContent>
              </Select>
            </div>
          </div>
          <div className="space-y-2">
            <Label htmlFor="bundle_price">Bundle Sale Price ($)</Label>
            <Input id="bundle_price" type="number" step="0.01" value={formData.sale_price || 0}
              onChange={(e) => handleChange('sale_price', e.target.value)} />
          </div>
          <div className="flex items-center gap-3">
            <Button type="button" variant="outline" size="sm" onClick={handleAISplit} disabled={isSplitting} className="gap-1">
              {isSplitting ? <Loader2 className="w-3.5 h-3.5 animate-spin" /> : <Sparkles className="w-3.5 h-3.5" />}
              Suggest split with AI
            </Button>
            <div className="text-sm text-slate-600">
              Part ${(formData.part_price_share || 0).toFixed(2)} · Service ${(formData.service_price_share || 0).toFixed(2)}
            </div>
          </div>
          {splitError && <p className="text-xs text-red-600">{splitError}</p>}
          <p className="text-xs text-slate-500">
            Required: a linked Part and Service. AI suggests the price split; fallback weights by unit cost.
          </p>
        </div>
      )}

      {!isRepair && (
        <div className="grid grid-cols-2 gap-4">
          <div className="space-y-2">
            <Label htmlFor="unit_cost">Unit Cost ($)</Label>
            <Input id="unit_cost" type="number" step="0.01" value={formData.unit_cost || 0} onChange={(e) => handleChange('unit_cost', e.target.value)} />
          </div>
          <div className="space-y-2">
            <Label htmlFor="sale_price">Sale Price ($)</Label>
            <Input id="sale_price" type="number" step="0.01" value={formData.sale_price || 0} onChange={(e) => handleChange('sale_price', e.target.value)} />
          </div>
        </div>
      )}

      {isPart && (
        <div className="space-y-2">
          <Label htmlFor="min_stock_level">Min. Stock Level</Label>
          <Input id="min_stock_level" type="number" value={formData.min_stock_level || 0} onChange={(e) => handleChange('min_stock_level', e.target.value)} />
        </div>
      )}

      <div className="pt-6 flex justify-end">
        <Button type="submit" disabled={isLoading} className="bg-gradient-to-r from-blue-500 to-blue-600 hover:from-blue-600 hover:to-blue-700 text-white">
          {isLoading ? 'Saving...' : 'Save Item'}
        </Button>
      </div>
    </form>
  );
}
```

# #src/components/inventory/SerialNumberManager.jsx
```jsx
import React, { useState, useEffect, useCallback } from 'react';
import { SerialNumber, InventoryItem } from '@/entities/all';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from '@/components/ui/table';
import { Plus, Trash2, Wand2, Loader2 } from 'lucide-react';

const buildSerial = (sku, seq) => {
  const base = (sku || 'ITEM').toUpperCase().replace(/[^A-Z0-9]/g, '').slice(0, 6) || 'ITEM';
  return `${base}-${String(seq).padStart(4, '0')}`;
};

export default function SerialNumberManager({ item, onSerialsChange }) {
  const [serials, setSerials] = useState([]);
  const [newSerial, setNewSerial] = useState('');
  const [genCount, setGenCount] = useState(1);
  const [isLoading, setIsLoading] = useState(true);
  const [isGenerating, setIsGenerating] = useState(false);

  const loadSerials = useCallback(async () => {
    setIsLoading(true);
    try {
      const fetchedSerials = await SerialNumber.filter({ inventory_item_id: item.id, status: 'in_stock' });
      setSerials(fetchedSerials);
    } catch (error) {
      console.error("Failed to load serial numbers:", error);
    } finally {
      setIsLoading(false);
    }
  }, [item.id]);

  useEffect(() => { loadSerials(); }, [loadSerials]);

  const afterChange = async (stockDelta) => {
    await InventoryItem.update(item.id, { current_stock: Math.max(0, (item.current_stock || 0) + stockDelta) });
    await loadSerials();
    if (onSerialsChange) onSerialsChange();
  };

  const handleAddSerial = async () => {
    if (!newSerial.trim()) return;
    try {
      await SerialNumber.create({
        serial_number: newSerial,
        inventory_item_id: item.id,
        status: 'in_stock',
        custom_serial: true,
      });
      setNewSerial('');
      await afterChange(1);
    } catch (error) {
      console.error("Failed to add serial number:", error);
    }
  };

  const handleAutoGenerate = async () => {
    const count = Math.max(1, parseInt(genCount, 10) || 1);
    setIsGenerating(true);
    try {
      const startSeq = (serials.length || 0) + 1;
      const toCreate = Array.from({ length: count }, (_, i) => ({
        serial_number: buildSerial(item.sku, startSeq + i),
        inventory_item_id: item.id,
        status: 'in_stock',
        custom_serial: false,
      }));
      await SerialNumber.bulkCreate(toCreate);
      await afterChange(count);
    } catch (error) {
      console.error("Failed to auto-generate serials:", error);
    }
    setIsGenerating(false);
  };

  const handleDeleteSerial = async (serialId) => {
    try {
      await SerialNumber.delete(serialId);
      await afterChange(-1);
    } catch (error) {
      console.error("Failed to delete serial number:", error);
    }
  };

  return (
    <div className="space-y-4">
      {item.serial_mode !== 'manual' && (
        <div className="flex gap-2 items-center bg-blue-50 border border-blue-100 rounded-lg p-2">
          <Wand2 className="w-4 h-4 text-blue-600 shrink-0" />
          <Input
            type="number" min={1}
            placeholder="Count"
            value={genCount}
            onChange={(e) => setGenCount(e.target.value)}
            className="h-8 w-24 text-sm"
          />
          <Button size="sm" onClick={handleAutoGenerate} disabled={isGenerating} className="bg-blue-600 hover:bg-blue-700 text-white">
            {isGenerating ? <Loader2 className="w-4 h-4 animate-spin" /> : 'Auto-generate'}
          </Button>
          <span className="text-xs text-slate-500 hidden sm:inline">Generates from SKU: {buildSerial(item.sku, (serials.length||0)+1)}…</span>
        </div>
      )}
      <div className="flex gap-2">
        <Input
          placeholder="Enter serial number manually"
          value={newSerial}
          onChange={(e) => setNewSerial(e.target.value)}
          onKeyDown={(e) => e.key === 'Enter' && (e.preventDefault(), handleAddSerial())}
        />
        <Button onClick={handleAddSerial}><Plus className="w-4 h-4 mr-2" />Add</Button>
      </div>
      <div className="border rounded-md max-h-64 overflow-y-auto">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Serial Number</TableHead>
              <TableHead>Status</TableHead>
              <TableHead className="text-right">Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {isLoading ? (
              <TableRow><TableCell colSpan={3} className="text-center">Loading...</TableCell></TableRow>
            ) : serials.length > 0 ? (
              serials.map(serial => (
                <TableRow key={serial.id}>
                  <TableCell className="font-medium font-mono text-xs">{serial.serial_number}</TableCell>
                  <TableCell>
                    <span className="bg-green-100 text-green-800 text-xs font-medium mr-2 px-2.5 py-0.5 rounded-full">
                      {serial.status.replace('_', ' ')}
                    </span>
                  </TableCell>
                  <TableCell className="text-right">
                    <Button variant="ghost" size="icon" onClick={() => handleDeleteSerial(serial.id)}>
                      <Trash2 className="w-4 h-4 text-red-500" />
                    </Button>
                  </TableCell>
                </TableRow>
              ))
            ) : (
              <TableRow><TableCell colSpan={3} className="text-center">No 'in stock' serial numbers found.</TableCell></TableRow>
            )}
          </TableBody>
        </Table>
      </div>
    </div>
  );
}
``