# RepairX — Verbatim Source · Components (part 2 of 3)

> Each block is the exact contents of the file at the heading path. Recreate by writing each block back to its path. Shared/kanban/inventory in `BACKUP-Source-2a-Components.md`; dashboard components in `BACKUP-Source-2c-Dashboard.md`.

# #src/components/repair/RepairDetailModal.jsx
```jsx
import React, { useState, useEffect } from 'react';
import { RepairJob, Customer, Asset } from '@/entities/all';
import { Dialog, DialogContent } from '@/components/ui/dialog';
import { Badge } from '@/components/ui/badge';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Switch } from '@/components/ui/switch';
import { User, Smartphone, Clock, Wrench, Bell } from 'lucide-react';
import { format } from 'date-fns';
import InlineEditField from '@/components/InlineEditField';
import JobLineItems from '@/components/repair/JobLineItems';
import JobComments from '@/components/repair/JobComments';

const STATUS_CONFIG = {
  intake:          { label: 'Intake',           color: 'bg-slate-100 text-slate-700' },
  diagnosis:       { label: 'Diagnosis',         color: 'bg-blue-100 text-blue-700' },
  waiting_parts:   { label: 'Waiting Parts',     color: 'bg-yellow-100 text-yellow-700' },
  in_repair:       { label: 'In Repair',         color: 'bg-orange-100 text-orange-700' },
  quality_check:   { label: 'Quality Check',     color: 'bg-purple-100 text-purple-700' },
  ready:           { label: 'Ready',             color: 'bg-green-100 text-green-700' },
  collected:       { label: 'Collected',         color: 'bg-emerald-100 text-emerald-700' },
  cancelled:       { label: 'Cancelled',         color: 'bg-red-100 text-red-700' },
};

const PRIORITY_CONFIG = {
  low: 'bg-green-100 text-green-700',
  medium: 'bg-yellow-100 text-yellow-700',
  high: 'bg-orange-100 text-orange-700',
  urgent: 'bg-red-100 text-red-700',
};
const PRIORITIES = ['low', 'medium', 'high', 'urgent'];

export default function RepairDetailModal({ job: initialJob, onClose, onChanged }) {
  const [job, setJob] = useState(initialJob);
  const [customer, setCustomer] = useState(null);
  const [asset, setAsset] = useState(null);

  // Background fetch for extra display details (serial, email) — non-blocking, no spinner.
  useEffect(() => {
    if (initialJob.customer_id) Customer.list().then(cs => setCustomer(cs.find(c => c.id === initialJob.customer_id) || null)).catch(() => {});
    if (initialJob.asset_id) Asset.list().then(as => setAsset(as.find(a => a.id === initialJob.asset_id) || null)).catch(() => {});
  }, [initialJob.id]);

  const update = async (patch) => {
    await RepairJob.update(job.id, patch);
    setJob(j => ({ ...j, ...patch }));
    onChanged && onChanged();
  };

  const statusCfg = STATUS_CONFIG[job.status] || STATUS_CONFIG.intake;

  return (
    <Dialog open={true} onOpenChange={o => !o && onClose()}>
      <DialogContent className="sm:max-w-4xl max-h-[92vh] overflow-y-auto p-0">
        <div className="space-y-5 p-6">
          {/* Header */}
          <div>
            <div className="text-xs text-slate-400 mb-1 flex items-center gap-1"><Wrench className="w-3 h-3" /> Ticket</div>
            <InlineEditField value={job.title} onSave={v => update({ title: v })} placeholder="Untitled" className="text-2xl font-bold text-slate-900" />
            <div className="flex items-center gap-2 mt-2 flex-wrap">
              <Badge className={statusCfg.color}>{statusCfg.label}</Badge>
              <Badge className={PRIORITY_CONFIG[job.priority]}>{job.priority}</Badge>
              {job.tags?.map(t => <Badge key={t} variant="outline" className="text-xs">{t}</Badge>)}
            </div>
          </div>

          {/* Status flow */}
          <Card className="border-0 shadow-md bg-white">
            <CardContent className="p-4">
              <div className="flex flex-wrap gap-2">
                {Object.entries(STATUS_CONFIG).map(([key, cfg]) => (
                  <button
                    key={key}
                    onClick={() => update({ status: key })}
                    className={`px-3 py-1.5 rounded-full text-sm font-medium border transition-all ${job.status === key ? cfg.color + ' border-current ring-2 ring-offset-1 ring-current/30' : 'bg-slate-50 text-slate-500 border-slate-200 hover:bg-slate-100'}`}
                  >
                    {cfg.label}
                  </button>
                ))}
              </div>
            </CardContent>
          </Card>

          {/* Priority + scheduling */}
          <Card className="border-0 shadow-md bg-white">
            <CardContent className="p-4 space-y-3">
              <div className="flex flex-wrap items-center gap-2">
                <span className="text-xs text-slate-400 mr-1">Priority</span>
                {PRIORITIES.map(p => (
                  <button
                    key={p}
                    onClick={() => update({ priority: p })}
                    className={`px-2.5 py-1 rounded-full text-xs font-medium border transition-all ${job.priority === p ? PRIORITY_CONFIG[p] + ' border-current' : 'bg-slate-50 text-slate-500 border-slate-200 hover:bg-slate-100'}`}
                  >
                    {p}
                  </button>
                ))}
              </div>
              <div className="grid grid-cols-2 gap-4 text-sm">
                <div>
                  <p className="text-xs text-slate-400 mb-1 flex items-center gap-1"><Clock className="w-3 h-3" />Estimated (min)</p>
                  <InlineEditField type="number" value={job.estimated_duration_minutes} onSave={v => update({ estimated_duration_minutes: parseInt(v) || 0 })} placeholder="—" />
                </div>
                <div>
                  <p className="text-xs text-slate-400 mb-1">Due date</p>
                  <InlineEditField
                    type="datetime-local"
                    value={job.due_date ? job.due_date.slice(0, 16) : ''}
                    onSave={v => update({ due_date: v })}
                    display={v => v ? format(new Date(v), 'MMM d, h:mm a') : <span className="text-slate-400 italic">—</span>}
                  />
                </div>
              </div>
              <div>
                <p className="text-xs text-slate-400 mb-1">Assignee</p>
                <InlineEditField value={job.assignee} onSave={v => update({ assignee: v })} placeholder="Unassigned" />
              </div>
            </CardContent>
          </Card>

          {/* Customer & Device */}
          <div className="grid md:grid-cols-2 gap-5">
            <Card className="border-0 shadow-md bg-white">
              <CardHeader className="pb-2"><CardTitle className="text-base flex items-center gap-2"><User className="w-4 h-4 text-blue-500" />Customer</CardTitle></CardHeader>
              <CardContent className="space-y-1 text-sm">
                <InlineEditField value={job.customer_name || customer?.name} onSave={v => update({ customer_name: v })} placeholder="No name" className="font-semibold text-slate-800" />
                <InlineEditField value={job.customer_contact || customer?.phone || customer?.email} onSave={v => update({ customer_contact: v })} placeholder="No contact" className="text-slate-500" />
                {customer?.email && job.customer_contact !== customer.email && <p className="text-slate-500">{customer.email}</p>}
              </CardContent>
            </Card>
            <Card className="border-0 shadow-md bg-white">
              <CardHeader className="pb-2"><CardTitle className="text-base flex items-center gap-2"><Smartphone className="w-4 h-4 text-purple-500" />Device</CardTitle></CardHeader>
              <CardContent className="space-y-1 text-sm">
                <InlineEditField value={job.device_model || asset?.model} onSave={v => update({ device_model: v })} placeholder="No model" className="font-semibold text-slate-800" />
                <InlineEditField value={job.device_type || asset?.device_type} onSave={v => update({ device_type: v })} placeholder="No type" className="text-slate-500" />
                {asset && (
                  <InlineEditField
                    value={asset.serial_number}
                    onSave={async v => { await Asset.update(asset.id, { serial_number: v }); setAsset(a => ({ ...a, serial_number: v })); onChanged && onChanged(); }}
                    display={v => v ? <span className="text-slate-400 font-mono text-xs">SN: {v}</span> : <span className="text-slate-400 italic text-xs">SN: —</span>}
                  />
                )}
              </CardContent>
            </Card>
          </div>

          {/* Parts & Services */}
          <JobLineItems job={job} onUpdate={updated => { setJob(updated); onChanged && onChanged(); }} />

          {/* Repair Details */}
          <Card className="border-0 shadow-md bg-white">
            <CardHeader className="pb-2"><CardTitle className="text-base flex items-center gap-2"><Wrench className="w-4 h-4 text-orange-500" />Repair Details</CardTitle></CardHeader>
            <CardContent className="space-y-3 text-sm">
              <div>
                <p className="text-xs text-slate-400 mb-1">Issue Description</p>
                <InlineEditField multiline value={job.issue_description} onSave={v => update({ issue_description: v })} placeholder="No issue noted" className="text-slate-700" />
              </div>
              <div>
                <p className="text-xs text-slate-400 mb-1">Internal Notes</p>
                <InlineEditField multiline value={job.notes} onSave={v => update({ notes: v })} placeholder="No internal notes" className="text-slate-700" />
              </div>
              <div className="flex items-center gap-3 p-3 bg-blue-50 rounded-lg">
                <Switch checked={!!job.auto_notify} onCheckedChange={v => update({ auto_notify: v })} />
                <div>
                  <p className="text-sm font-medium text-slate-800 flex items-center gap-1.5"><Bell className="w-3.5 h-3.5 text-blue-500" />Auto-notify customer</p>
                  <p className="text-xs text-slate-500">Send a canned message when ordered parts arrive for this job.</p>
                </div>
              </div>
            </CardContent>
          </Card>

          {/* Comments */}
          <Card className="border-0 shadow-md bg-white">
            <CardContent className="p-6">
              <JobComments jobId={job.id} />
            </CardContent>
          </Card>
        </div>
      </DialogContent>
    </Dialog>
  );
}
```

# #src/components/repair/JobLineItems.jsx
```jsx
import React, { useState, useEffect } from 'react';
import { base44 } from '@/api/base44Client';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import { Input } from '@/components/ui/input';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import { Package, Plus, Trash2, ShoppingBag } from 'lucide-react';

const InventoryItem = base44.entities.InventoryItem;
const RepairJob = base44.entities.RepairJob;

const TYPE_COLORS = {
  part:    'bg-blue-100 text-blue-700',
  service: 'bg-purple-100 text-purple-700',
  repair:  'bg-orange-100 text-orange-700',
};

export default function JobLineItems({ job, onUpdate }) {
  const [inventory, setInventory] = useState([]);
  const [lineItems, setLineItems] = useState(job.line_items || []);
  const [adding, setAdding] = useState(false);
  const [selectedItemId, setSelectedItemId] = useState('');
  const [qty, setQty] = useState(1);
  const [isSaving, setIsSaving] = useState(false);
  const [search, setSearch] = useState('');

  useEffect(() => {
    InventoryItem.list().then(setInventory);
  }, []);

  useEffect(() => {
    setLineItems(job.line_items || []);
  }, [job.line_items]);

  const filtered = inventory.filter(i =>
    i.name.toLowerCase().includes(search.toLowerCase()) || (i.sku || '').toLowerCase().includes(search.toLowerCase())
  );

  const handleAdd = async () => {
    const item = inventory.find(i => i.id === selectedItemId);
    if (!item) return;
    const newLine = {
      item_id: item.id,
      item_name: item.name,
      item_type: item.item_type || 'part',
      sku: item.sku,
      qty: Number(qty),
      unit_price: item.sale_price || 0,
      ...(item.item_type === 'repair' ? {
        part_price_share: item.part_price_share,
        service_price_share: item.service_price_share,
      } : {}),
    };
    const updated = [...lineItems, newLine];
    setIsSaving(true);
    await RepairJob.update(job.id, { line_items: updated });
    setLineItems(updated);
    setAdding(false);
    setSelectedItemId('');
    setQty(1);
    setSearch('');
    setIsSaving(false);
    onUpdate && onUpdate({ ...job, line_items: updated });
  };

  const handleRemove = async (idx) => {
    const updated = lineItems.filter((_, i) => i !== idx);
    await RepairJob.update(job.id, { line_items: updated });
    setLineItems(updated);
    onUpdate && onUpdate({ ...job, line_items: updated });
  };

  const total = lineItems.reduce((sum, l) => sum + (l.unit_price * l.qty), 0);

  return (
    <Card className="border-0 shadow-md bg-white">
      <CardHeader className="pb-3 flex flex-row items-center justify-between">
        <CardTitle className="text-base flex items-center gap-2">
          <ShoppingBag className="w-4 h-4 text-blue-500" /> Parts &amp; Services
        </CardTitle>
        {!adding && (
          <Button size="sm" variant="outline" onClick={() => setAdding(true)} className="h-7 text-xs gap-1">
            <Plus className="w-3 h-3" /> Add Item
          </Button>
        )}
      </CardHeader>

      <CardContent className="space-y-3">
        {adding && (
          <div className="border border-slate-200 rounded-lg p-3 space-y-3 bg-slate-50">
            <Input
              placeholder="Search by name or SKU…"
              value={search}
              onChange={e => setSearch(e.target.value)}
              className="h-8 text-sm"
            />
            <Select value={selectedItemId} onValueChange={setSelectedItemId}>
              <SelectTrigger className="h-8 text-sm"><SelectValue placeholder="Select item…" /></SelectTrigger>
              <SelectContent>
                {filtered.map(i => (
                  <SelectItem key={i.id} value={i.id}>
                    <span className="flex items-center gap-2">
                      <span className={`text-xs px-1.5 py-0.5 rounded font-medium ${TYPE_COLORS[i.item_type] || TYPE_COLORS.part}`}>{i.item_type || 'part'}</span>
                      {i.name} — ${(i.sale_price || 0).toFixed(2)}
                    </span>
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
            <div className="flex items-center gap-2">
              <label className="text-xs text-slate-500 shrink-0">Qty</label>
              <Input type="number" min={1} value={qty} onChange={e => setQty(e.target.value)} className="h-8 text-sm w-20" />
              <div className="flex gap-2 ml-auto">
                <Button size="sm" variant="outline" className="h-7 text-xs" onClick={() => { setAdding(false); setSearch(''); }}>Cancel</Button>
                <Button size="sm" className="h-7 text-xs bg-blue-600 hover:bg-blue-700 text-white" onClick={handleAdd} disabled={!selectedItemId || isSaving}>
                  {isSaving ? 'Adding…' : 'Add'}
                </Button>
              </div>
            </div>
          </div>
        )}

        {lineItems.length === 0 && !adding ? (
          <p className="text-sm text-slate-400 text-center py-4">No parts or services added yet.</p>
        ) : (
          <div className="space-y-2">
            {lineItems.map((line, idx) => (
              <div key={idx} className="flex items-center justify-between gap-2 text-sm py-1.5 px-2 rounded-lg hover:bg-slate-50 group">
                <div className="flex items-center gap-2 min-w-0">
                  <Badge className={`${TYPE_COLORS[line.item_type] || TYPE_COLORS.part} text-xs shrink-0`}>{line.item_type || 'part'}</Badge>
                  <span className="font-medium text-slate-800 truncate">{line.item_name}</span>
                  {line.sku && <span className="text-slate-400 text-xs hidden sm:inline">{line.sku}</span>}
                  {line.item_type === 'repair' && (line.part_price_share != null || line.service_price_share != null) && (
                    <span className="text-slate-400 text-xs hidden md:inline">Part ${(line.part_price_share||0).toFixed(2)} · Svc ${(line.service_price_share||0).toFixed(2)}</span>
                  )}
                </div>
                <div className="flex items-center gap-3 shrink-0">
                  <span className="text-slate-500 text-xs">×{line.qty}</span>
                  <span className="font-medium text-slate-700">${(line.unit_price * line.qty).toFixed(2)}</span>
                  <button onClick={() => handleRemove(idx)} className="opacity-0 group-hover:opacity-100 text-red-400 hover:text-red-600 transition-opacity">
                    <Trash2 className="w-3.5 h-3.5" />
                  </button>
                </div>
              </div>
            ))}
            <div className="flex justify-end pt-2 border-t border-slate-100">
              <span className="text-sm font-semibold text-slate-800">Total: ${total.toFixed(2)}</span>
            </div>
          </div>
        )}
      </CardContent>
    </Card>
  );
}
```

# #src/components/repair/JobComments.jsx
```jsx
import React, { useState, useEffect, useRef, useCallback } from 'react';
import { base44 } from '@/api/base44Client';
import { Button } from '@/components/ui/button';
import { Send, MessageSquare, AtSign, Package, Trash2 } from 'lucide-react';
import VariableTextarea from '@/components/VariableTextarea';
import { JOB_VARIABLES } from '@/lib/variables';
import { format } from 'date-fns';

const Comment = base44.entities.Comment;
const InventoryItem = base44.entities.InventoryItem;

// Parse body and highlight @mentions
function CommentBody({ body }) {
  const parts = body.split(/(@\[[^\]]+\]\([^)]+\))/g);
  return (
    <span>
      {parts.map((part, i) => {
        const userMatch = part.match(/^@\[([^\]]+)\]\(user:[^)]+\)$/);
        const invMatch = part.match(/^@\[([^\]]+)\]\(inv:[^)]+\)$/);
        if (userMatch) return <span key={i} className="inline-flex items-center gap-0.5 bg-blue-100 text-blue-700 rounded px-1 text-xs font-medium"><AtSign className="w-2.5 h-2.5" />{userMatch[1]}</span>;
        if (invMatch) return <span key={i} className="inline-flex items-center gap-0.5 bg-emerald-100 text-emerald-700 rounded px-1 text-xs font-medium"><Package className="w-2.5 h-2.5" />{invMatch[1]}</span>;
        return <span key={i}>{part}</span>;
      })}
    </span>
  );
}

export default function JobComments({ jobId }) {
  const [comments, setComments] = useState([]);
  const [body, setBody] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [currentUser, setCurrentUser] = useState(null);
  const [users, setUsers] = useState([]);
  const [inventory, setInventory] = useState([]);

  // Mention popup state
  const [showMention, setShowMention] = useState(false);
  const [mentionQuery, setMentionQuery] = useState('');
  const [mentionType, setMentionType] = useState('user'); // 'user' | 'inv'
  const [mentionStart, setMentionStart] = useState(null);
  const textareaRef = useRef(null);

  useEffect(() => {
    loadAll();
  }, [jobId]);

  const loadAll = async () => {
    const [me, allComments, allUsers, allInv] = await Promise.all([
      base44.auth.me(),
      Comment.filter({ job_id: jobId }, 'created_date'),
      base44.entities.User.list(),
      InventoryItem.list(),
    ]);
    setCurrentUser(me);
    setComments(allComments);
    setUsers(allUsers);
    setInventory(allInv);
  };

  const handleInput = (e) => {
    const val = e.target.value;
    setBody(val);

    const cursor = e.target.selectionStart;
    // Find the last @ before cursor that hasn't been closed
    const textUpToCursor = val.slice(0, cursor);
    const atMatch = textUpToCursor.match(/@(\w*)$/);
    const hashMatch = textUpToCursor.match(/#(\w*)$/);

    if (atMatch) {
      setMentionQuery(atMatch[1]);
      setMentionType('user');
      setMentionStart(cursor - atMatch[0].length);
      setShowMention(true);
    } else if (hashMatch) {
      setMentionQuery(hashMatch[1]);
      setMentionType('inv');
      setMentionStart(cursor - hashMatch[0].length);
      setShowMention(true);
    } else {
      setShowMention(false);
    }
  };

  const insertMention = (item) => {
    const trigger = mentionType === 'user' ? '@' : '#';
    const tag = mentionType === 'user'
      ? `@[${item.full_name || item.email}](user:${item.id})`
      : `@[${item.name}](inv:${item.id})`;

    const before = body.slice(0, mentionStart);
    const after = body.slice(textareaRef.current?.selectionStart || mentionStart + mentionQuery.length + 1);
    setBody(before + tag + ' ' + after);
    setShowMention(false);
    setTimeout(() => textareaRef.current?.focus(), 0);
  };

  const handleKeyDown = (e) => {
    if (showMention && (e.key === 'Escape')) {
      setShowMention(false);
    }
    if (e.key === 'Enter' && (e.metaKey || e.ctrlKey)) {
      e.preventDefault();
      handleSubmit();
    }
  };

  const handleSubmit = async () => {
    if (!body.trim()) return;
    setSubmitting(true);

    // Extract tagged IDs from body
    const taggedUsers = [...body.matchAll(/@\[[^\]]+\]\(user:([^)]+)\)/g)].map(m => m[1]);
    const taggedInventory = [...body.matchAll(/@\[[^\]]+\]\(inv:([^)]+)\)/g)].map(m => m[1]);

    await Comment.create({
      job_id: jobId,
      body: body.trim(),
      author_id: currentUser?.id,
      author_name: currentUser?.full_name || currentUser?.email || 'Unknown',
      tagged_users: taggedUsers,
      tagged_inventory: taggedInventory,
    });
    setBody('');
    setSubmitting(false);
    const updated = await Comment.filter({ job_id: jobId }, 'created_date');
    setComments(updated);
  };

  const handleDelete = async (commentId) => {
    await Comment.delete(commentId);
    setComments(c => c.filter(x => x.id !== commentId));
  };

  // Filtered mention suggestions
  const mentionItems = mentionType === 'user'
    ? users.filter(u => (u.full_name || u.email || '').toLowerCase().includes(mentionQuery.toLowerCase()))
    : inventory.filter(i => (i.name || '').toLowerCase().includes(mentionQuery.toLowerCase()));

  return (
    <div className="space-y-4">
      <h3 className="text-base font-semibold text-slate-800 flex items-center gap-2">
        <MessageSquare className="w-4 h-4 text-blue-500" />
        Comments <span className="text-slate-400 font-normal text-sm">({comments.length})</span>
      </h3>

      {/* Comment list */}
      <div className="space-y-3">
        {comments.length === 0 && (
          <p className="text-sm text-slate-400 italic text-center py-4">No comments yet. Start the conversation!</p>
        )}
        {comments.map(c => (
          <div key={c.id} className="flex gap-3 group">
            <div className="w-7 h-7 rounded-full bg-gradient-to-br from-blue-400 to-purple-500 flex items-center justify-center text-white text-xs font-bold flex-shrink-0 mt-0.5">
              {(c.author_name || '?')[0].toUpperCase()}
            </div>
            <div className="flex-1 min-w-0">
              <div className="flex items-baseline gap-2">
                <span className="text-sm font-semibold text-slate-800">{c.author_name || 'Unknown'}</span>
                <span className="text-xs text-slate-400">{format(new Date(c.created_date), 'MMM d, h:mm a')}</span>
              </div>
              <p className="text-sm text-slate-700 mt-0.5 leading-relaxed break-words">
                <CommentBody body={c.body} />
              </p>
              {(c.tagged_inventory?.length > 0) && (
                <div className="flex flex-wrap gap-1 mt-1">
                  {c.tagged_inventory.map(invId => {
                    const inv = inventory.find(i => i.id === invId);
                    return inv ? (
                      <span key={invId} className="inline-flex items-center gap-0.5 text-xs bg-emerald-50 text-emerald-600 border border-emerald-200 rounded px-1.5 py-0.5">
                        <Package className="w-2.5 h-2.5" />{inv.name}
                      </span>
                    ) : null;
                  })}
                </div>
              )}
            </div>
            {c.author_id === currentUser?.id && (
              <button onClick={() => handleDelete(c.id)} className="opacity-0 group-hover:opacity-100 transition-opacity text-slate-300 hover:text-red-400 mt-0.5">
                <Trash2 className="w-3.5 h-3.5" />
              </button>
            )}
          </div>
        ))}
      </div>

      {/* Input area */}
      <div className="relative">
        <div className="flex gap-2 items-start">
          <div className="w-7 h-7 rounded-full bg-gradient-to-br from-slate-400 to-slate-600 flex items-center justify-center text-white text-xs font-bold flex-shrink-0 mt-1">
            {(currentUser?.full_name || currentUser?.email || '?')[0].toUpperCase()}
          </div>
          <div className="flex-1 relative">
            <VariableTextarea
              inputRef={textareaRef}
              value={body}
              onChange={handleInput}
              onKeyDown={handleKeyDown}
              variables={JOB_VARIABLES}
              rows={2}
              dropPosition="up"
              placeholder="Add a comment… use @ to tag a teammate, # to tag an inventory item, {{ for variables"
              className="w-full text-sm border border-slate-200 rounded-lg px-3 py-2 resize-none focus:outline-none focus:ring-1 focus:ring-blue-400 bg-white"
            />
            <p className="text-xs text-slate-400 mt-0.5">⌘+Enter to send</p>

            {/* Mention dropdown */}
            {showMention && mentionItems.length > 0 && (
              <div className="absolute z-50 bottom-full mb-1 left-0 w-64 bg-white border border-slate-200 rounded-lg shadow-lg overflow-hidden">
                <div className="px-2 py-1.5 bg-slate-50 border-b border-slate-100 text-xs text-slate-500 font-medium">
                  {mentionType === 'user' ? 'Tag a teammate' : 'Tag an inventory item'}
                </div>
                <ul className="max-h-40 overflow-y-auto">
                  {mentionItems.slice(0, 8).map(item => (
                    <li
                      key={item.id}
                      onMouseDown={(e) => { e.preventDefault(); insertMention(item); }}
                      className="px-3 py-2 hover:bg-slate-50 cursor-pointer flex items-center gap-2 text-sm"
                    >
                      {mentionType === 'user' ? (
                        <>
                          <div className="w-5 h-5 rounded-full bg-blue-100 text-blue-600 flex items-center justify-center text-xs font-bold">
                            {(item.full_name || item.email || '?')[0].toUpperCase()}
                          </div>
                          <span className="text-slate-700">{item.full_name || item.email}</span>
                        </>
                      ) : (
                        <>
                          <Package className="w-4 h-4 text-emerald-500" />
                          <span className="text-slate-700">{item.name}</span>
                          {item.sku && <span className="text-slate-400 text-xs ml-auto">{item.sku}</span>}
                        </>
                      )}
                    </li>
                  ))}
                </ul>
              </div>
            )}
          </div>
          <Button
            size="sm"
            onClick={handleSubmit}
            disabled={submitting || !body.trim()}
            className="bg-blue-600 hover:bg-blue-700 text-white mt-1"
          >
            <Send className="w-3.5 h-3.5" />
          </Button>
        </div>
      </div>
    </div>
  );
}
```

# #src/components/po/POStatusBadge.jsx
```jsx
import React from 'react';
import { Badge } from '@/components/ui/badge';

const STATUS = {
  draft:        { label: 'Draft',        cls: 'bg-slate-100 text-slate-600' },
  sent:         { label: 'Sent',         cls: 'bg-blue-100 text-blue-700' },
  acknowledged: { label: 'Acknowledged', cls: 'bg-indigo-100 text-indigo-700' },
  shipped:      { label: 'Shipped',      cls: 'bg-yellow-100 text-yellow-700' },
  received:     { label: 'Received',     cls: 'bg-green-100 text-green-700' },
  cancelled:    { label: 'Cancelled',    cls: 'bg-red-100 text-red-700' },
};

export default function POStatusBadge({ status }) {
  const cfg = STATUS[status] || STATUS.draft;
  return <Badge className={`${cfg.cls} text-xs`}>{cfg.label}</Badge>;
}
```

# #src/components/po/POLineItemsEditor.jsx
```jsx
import React, { useState } from 'react';
import { Input } from '@/components/ui/input';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import { Plus, Trash2, Link2, AlertCircle } from 'lucide-react';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';

export default function POLineItemsEditor({ items, onChange, inventory }) {
  const addLine = () => {
    onChange([...items, { item_name: '', sku: '', quantity: 1, unit_cost: 0, total_cost: 0, inventory_item_id: '' }]);
  };

  const update = (idx, field, value) => {
    const next = items.map((it, i) => {
      if (i !== idx) return it;
      const updated = { ...it, [field]: value };
      if (field === 'quantity' || field === 'unit_cost') {
        updated.total_cost = (parseFloat(updated.quantity) || 0) * (parseFloat(updated.unit_cost) || 0);
      }
      if (field === 'inventory_item_id' && value) {
        const inv = inventory.find(x => x.id === value);
        if (inv) { updated.item_name = inv.name; updated.sku = inv.sku; updated.unit_cost = inv.unit_cost || 0; updated.total_cost = updated.unit_cost * (updated.quantity || 1); }
      }
      return updated;
    });
    onChange(next);
  };

  const remove = (idx) => onChange(items.filter((_, i) => i !== idx));

  return (
    <div className="space-y-2">
      <div className="hidden sm:grid grid-cols-12 gap-2 text-xs font-medium text-slate-500 px-1">
        <div className="col-span-4">Item</div>
        <div className="col-span-2">SKU</div>
        <div className="col-span-2">Linked</div>
        <div className="col-span-1">Qty</div>
        <div className="col-span-2">Unit Cost</div>
        <div className="col-span-1"></div>
      </div>

      {items.map((line, idx) => {
        const matched = inventory.find(i => i.id === line.inventory_item_id);
        return (
          <div key={idx} className="grid grid-cols-12 gap-2 items-center bg-slate-50 rounded-lg p-2">
            <div className="col-span-4">
              <Input
                value={line.item_name || ''}
                onChange={e => update(idx, 'item_name', e.target.value)}
                placeholder="Item name"
                className="h-8 text-sm"
              />
            </div>
            <div className="col-span-2">
              <Input
                value={line.sku || ''}
                onChange={e => update(idx, 'sku', e.target.value)}
                placeholder="SKU"
                className="h-8 text-sm"
              />
            </div>
            <div className="col-span-2">
              <Select value={line.inventory_item_id || '__none__'} onValueChange={v => update(idx, 'inventory_item_id', v === '__none__' ? '' : v)}>
                <SelectTrigger className="h-8 text-xs">
                  <SelectValue placeholder="Link…" />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="__none__">— New item —</SelectItem>
                  {inventory.map(i => (
                    <SelectItem key={i.id} value={i.id}>{i.name}</SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
            <div className="col-span-1">
              <Input type="number" min={1} value={line.quantity || 1} onChange={e => update(idx, 'quantity', e.target.value)} className="h-8 text-sm text-center px-1" />
            </div>
            <div className="col-span-2 flex items-center gap-1">
              <span className="text-slate-400 text-sm">$</span>
              <Input type="number" step="0.01" value={line.unit_cost || 0} onChange={e => update(idx, 'unit_cost', e.target.value)} className="h-8 text-sm px-1" />
            </div>
            <div className="col-span-1 flex justify-end">
              <button onClick={() => remove(idx)} className="text-slate-300 hover:text-red-500 transition-colors p-1">
                <Trash2 className="w-3.5 h-3.5" />
              </button>
            </div>
            {!line.inventory_item_id && line.item_name && (
              <div className="col-span-12 flex items-center gap-1 text-xs text-amber-600 px-1">
                <AlertCircle className="w-3 h-3" /> Will create a new inventory item on receive
              </div>
            )}
          </div>
        );
      })}

      <Button type="button" variant="outline" size="sm" onClick={addLine} className="w-full gap-1 h-8 border-dashed text-slate-500">
        <Plus className="w-3 h-3" /> Add line
      </Button>

      {items.length > 0 && (
        <div className="flex justify-end pt-1">
          <span className="text-sm font-semibold text-slate-700">
            Total: ${items.reduce((s, l) => s + (parseFloat(l.total_cost) || 0), 0).toFixed(2)}
          </span>
        </div>
      )}
    </div>
  );
}
```

# #src/components/po/POFormModal.jsx
```jsx
import React, { useState, useEffect, useRef } from 'react';
import { base44 } from '@/api/base44Client';
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogFooter, DialogClose } from '@/components/ui/dialog';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';
import { Label } from '@/components/ui/label';
import { Badge } from '@/components/ui/badge';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs';
import { AlertDialog, AlertDialogAction, AlertDialogCancel, AlertDialogContent, AlertDialogDescription, AlertDialogFooter, AlertDialogHeader, AlertDialogTitle } from '@/components/ui/alert-dialog';
import { Upload, Sparkles, PackageCheck, Loader2, AlertTriangle, CheckCircle, Mail } from 'lucide-react';
import POLineItemsEditor from './POLineItemsEditor';
import POStatusBadge from './POStatusBadge';
import { format } from 'date-fns';

const PurchaseOrder = base44.entities.PurchaseOrder;
const InventoryItem = base44.entities.InventoryItem;
const RepairJob = base44.entities.RepairJob;
const Customer = base44.entities.Customer;
const CannedMessage = base44.entities.CannedMessage;

const STATUSES = ['draft','sent','acknowledged','shipped','received','cancelled'];

const EMPTY_PO = {
  supplier: '', supplier_contact: '', po_number: '', order_date: '', expected_date: '',
  notes: '', status: 'draft', items: [], currency: 'USD', total_amount: 0,
};

function resolveTemplate(body, vars) {
  return body.replace(/\{\{(\w+)\}\}/g, (_, key) => vars[key] || '');
}

export default function POFormModal({ isOpen, po, onClose, onSave }) {
  const [form, setForm] = useState(EMPTY_PO);
  const [inventory, setInventory] = useState([]);
  const [isSaving, setIsSaving] = useState(false);
  const [isParsing, setIsParsing] = useState(false);
  const [isReceiving, setIsReceiving] = useState(false);
  const [receiveResult, setReceiveResult] = useState(null); // { notifications: [...] }
  const [confirmReceive, setConfirmReceive] = useState(false);
  const fileRef = useRef();

  useEffect(() => {
    if (isOpen) {
      setForm(po ? { ...EMPTY_PO, ...po } : EMPTY_PO);
      setReceiveResult(null);
      InventoryItem.list().then(setInventory);
    }
  }, [isOpen, po]);

  const set = (f, v) => setForm(p => ({ ...p, [f]: v }));

  const handleItemsChange = (items) => {
    const total = items.reduce((s, l) => s + (parseFloat(l.total_cost) || 0), 0);
    setForm(p => ({ ...p, items, total_amount: total }));
  };

  // ── AI Invoice Parsing ────────────────────────────────────────────────────
  const handleFileUpload = async (e) => {
    const file = e.target.files[0];
    if (!file) return;
    setIsParsing(true);
    try {
      const { file_url } = await base44.integrations.Core.UploadFile({ file });
      const result = await base44.integrations.Core.InvokeLLM({
        prompt: `You are a purchase order parser. Extract the supplier name, supplier contact, PO/invoice number, order date (ISO format YYYY-MM-DD), and all line items from this invoice or order slip document.
For each line item extract: item_name, sku (if present, else empty string), quantity (number), unit_cost (number), total_cost (number).
Return ONLY valid JSON matching this schema exactly.`,
        file_urls: [file_url],
        response_json_schema: {
          type: 'object',
          properties: {
            supplier: { type: 'string' },
            supplier_contact: { type: 'string' },
            po_number: { type: 'string' },
            order_date: { type: 'string' },
            items: {
              type: 'array',
              items: {
                type: 'object',
                properties: {
                  item_name: { type: 'string' },
                  sku: { type: 'string' },
                  quantity: { type: 'number' },
                  unit_cost: { type: 'number' },
                  total_cost: { type: 'number' },
                }
              }
            }
          }
        }
      });

      // Auto-match items to existing inventory by name/SKU similarity
      const matchedItems = (result.items || []).map(line => {
        const nameLower = (line.item_name || '').toLowerCase();
        const skuLower = (line.sku || '').toLowerCase();
        const match = inventory.find(inv =>
          (skuLower && inv.sku && inv.sku.toLowerCase() === skuLower) ||
          inv.name.toLowerCase() === nameLower
        );
        return { ...line, inventory_item_id: match ? match.id : '' };
      });

      setForm(p => ({
        ...p,
        supplier: result.supplier || p.supplier,
        supplier_contact: result.supplier_contact || p.supplier_contact,
        po_number: result.po_number || p.po_number,
        order_date: result.order_date || p.order_date,
        items: matchedItems,
        total_amount: matchedItems.reduce((s, l) => s + (l.total_cost || 0), 0),
        ai_parsed: true,
      }));
    } catch (err) {
      console.error('AI parsing failed:', err);
    }
    setIsParsing(false);
  };

  // ── Save PO ───────────────────────────────────────────────────────────────
  const handleSave = async () => {
    if (!form.supplier) return;
    setIsSaving(true);
    if (po?.id) {
      await PurchaseOrder.update(po.id, form);
    } else {
      await PurchaseOrder.create(form);
    }
    setIsSaving(false);
    onSave();
  };

  // ── Receive PO ────────────────────────────────────────────────────────────
  const handleReceive = async () => {
    setConfirmReceive(false);
    setIsReceiving(true);
    const notifications = [];

    try {
      // 1. For each line item: add stock or create new inventory item
      for (const line of form.items) {
        if (line.inventory_item_id) {
          const inv = inventory.find(i => i.id === line.inventory_item_id);
          if (inv) {
            await InventoryItem.update(line.inventory_item_id, {
              current_stock: (inv.current_stock || 0) + (line.quantity || 0),
            });
          }
        } else if (line.item_name) {
          // Create new inventory item
          await InventoryItem.create({
            name: line.item_name,
            sku: line.sku || `AUTO-${Date.now()}`,
            current_stock: line.quantity || 0,
            unit_cost: line.unit_cost || 0,
            sale_price: line.unit_cost || 0,
            item_type: 'part',
            category: 'spare_parts',
          });
        }
      }

      // 2. Refresh inventory in memory for matching below
      const freshInventory = await InventoryItem.list();

      // 3. Find repair jobs waiting on parts that match this PO's items
      const waitingJobs = await RepairJob.filter({ status: 'waiting_parts' });
      const cannedMessages = await CannedMessage.filter({ trigger: 'parts_arrived', is_active: true });
      const template = cannedMessages[0] || null;

      for (const job of waitingJobs) {
        if (!job.auto_notify) continue;
        // Check if any line item on this PO matches a line item on the job
        const jobLines = job.line_items || [];
        const poItemIds = new Set(form.items.map(l => l.inventory_item_id).filter(Boolean));
        const hasMatch = jobLines.some(jl => poItemIds.has(jl.item_id));
        if (!hasMatch) continue;

        // Look up customer
        let customer = null;
        if (job.customer_id) {
          const allCustomers = await Customer.list();
          customer = allCustomers.find(c => c.id === job.customer_id) || null;
        }
        const contactEmail = customer?.email || '';
        const contactName = job.customer_name || customer?.name || 'Customer';

        if (template && contactEmail) {
          const vars = {
            customer_name: contactName,
            customer_phone: customer?.phone || job.customer_contact || '',
            customer_email: contactEmail,
            ticket_id: job.id.slice(-6).toUpperCase(),
            job_title: job.title || '',
            device_model: job.device_model || '',
            device_type: job.device_type || '',
            status: job.status || '',
            due_date: job.due_date ? format(new Date(job.due_date), 'MMM d, yyyy') : '',
            shop_name: '',
          };
          const body = resolveTemplate(template.body, vars);
          const subject = resolveTemplate(template.subject || 'Update on your repair', vars);
          await base44.integrations.Core.SendEmail({ to: contactEmail, subject, body });
          notifications.push({ job, customer, email: contactEmail, message: body });
        } else {
          // No email — record as a manual notification needed
          notifications.push({ job, customer, email: null, message: template ? resolveTemplate(template.body, {
            customer_name: contactName, ticket_id: job.id.slice(-6).toUpperCase(),
            job_title: job.title || '', device_model: job.device_model || '',
          }) : null });
        }
      }

      // 4. Mark PO as received
      const today = format(new Date(), 'yyyy-MM-dd');
      await PurchaseOrder.update(po?.id || form.id, { status: 'received', received_date: today });
      setForm(p => ({ ...p, status: 'received', received_date: today }));
      setReceiveResult({ notifications });
    } catch (err) {
      console.error('Receive failed:', err);
    }
    setIsReceiving(false);
  };

  const isNew = !po?.id;
  const canReceive = !isNew && form.status !== 'received' && form.status !== 'cancelled' && (form.items || []).length > 0;

  return (
    <>
      <Dialog open={isOpen} onOpenChange={onClose}>
        <DialogContent className="sm:max-w-3xl bg-white max-h-[92vh] flex flex-col">
          <DialogHeader>
            <div className="flex items-center gap-3">
              <DialogTitle className="text-xl font-bold text-slate-800">
                {isNew ? 'New Purchase Order' : `PO ${form.po_number || po?.id?.slice(-6).toUpperCase()}`}
              </DialogTitle>
              {!isNew && <POStatusBadge status={form.status} />}
              {form.ai_parsed && <Badge className="bg-purple-100 text-purple-700 text-xs gap-1"><Sparkles className="w-3 h-3" />AI Parsed</Badge>}
            </div>
          </DialogHeader>

          <div className="flex-1 overflow-y-auto pr-1">
            <Tabs defaultValue="details" className="mt-2">
              <TabsList className="mb-4">
                <TabsTrigger value="details">Details</TabsTrigger>
                <TabsTrigger value="items">Line Items ({(form.items || []).length})</TabsTrigger>
                {receiveResult && <TabsTrigger value="result">Receive Result</TabsTrigger>}
              </TabsList>

              {/* ── Details Tab ── */}
              <TabsContent value="details" className="space-y-4">
                {/* AI Invoice Upload */}
                <div className="border-2 border-dashed border-slate-200 rounded-xl p-4 text-center bg-slate-50 hover:border-blue-300 transition-colors">
                  <input ref={fileRef} type="file" accept=".pdf,.png,.jpg,.jpeg,.csv,.xlsx" className="hidden" onChange={handleFileUpload} />
                  {isParsing ? (
                    <div className="flex items-center justify-center gap-2 text-blue-600">
                      <Loader2 className="w-5 h-5 animate-spin" />
                      <span className="text-sm font-medium">AI is parsing your invoice…</span>
                    </div>
                  ) : (
                    <button type="button" onClick={() => fileRef.current?.click()} className="flex flex-col items-center gap-1 w-full text-slate-400 hover:text-blue-600 transition-colors">
                      <Sparkles className="w-6 h-6" />
                      <span className="text-sm font-medium">Upload invoice / order slip to auto-fill with AI</span>
                      <span className="text-xs">PDF, PNG, JPG, CSV, XLSX</span>
                    </button>
                  )}
                </div>

                <div className="grid grid-cols-2 gap-4">
                  <div className="space-y-1">
                    <Label>Supplier <span className="text-red-500">*</span></Label>
                    <Input value={form.supplier} onChange={e => set('supplier', e.target.value)} placeholder="Acme Parts Co." />
                  </div>
                  <div className="space-y-1">
                    <Label>Supplier Contact</Label>
                    <Input value={form.supplier_contact || ''} onChange={e => set('supplier_contact', e.target.value)} placeholder="email or phone" />
                  </div>
                </div>

                <div className="grid grid-cols-3 gap-4">
                  <div className="space-y-1">
                    <Label>PO Number</Label>
                    <Input value={form.po_number || ''} onChange={e => set('po_number', e.target.value)} placeholder="PO-2024-001" />
                  </div>
                  <div className="space-y-1">
                    <Label>Order Date</Label>
                    <Input type="date" value={form.order_date || ''} onChange={e => set('order_date', e.target.value)} />
                  </div>
                  <div className="space-y-1">
                    <Label>Expected Date</Label>
                    <Input type="date" value={form.expected_date || ''} onChange={e => set('expected_date', e.target.value)} />
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-4">
                  <div className="space-y-1">
                    <Label>Status</Label>
                    <Select value={form.status} onValueChange={v => set('status', v)}>
                      <SelectTrigger><SelectValue /></SelectTrigger>
                      <SelectContent>
                        {STATUSES.map(s => <SelectItem key={s} value={s}>{s.charAt(0).toUpperCase() + s.slice(1)}</SelectItem>)}
                      </SelectContent>
                    </Select>
                  </div>
                  <div className="space-y-1">
                    <Label>Currency</Label>
                    <Input value={form.currency || 'USD'} onChange={e => set('currency', e.target.value)} placeholder="USD" />
                  </div>
                </div>

                <div className="space-y-1">
                  <Label>Notes</Label>
                  <Textarea value={form.notes || ''} onChange={e => set('notes', e.target.value)} rows={2} placeholder="Internal notes…" />
                </div>
              </TabsContent>

              {/* ── Items Tab ── */}
              <TabsContent value="items">
                <POLineItemsEditor
                  items={form.items || []}
                  onChange={handleItemsChange}
                  inventory={inventory}
                />
              </TabsContent>

              {/* ── Receive Result Tab ── */}
              {receiveResult && (
                <TabsContent value="result" className="space-y-4">
                  <div className="flex items-center gap-2 text-green-700 bg-green-50 p-3 rounded-lg">
                    <CheckCircle className="w-5 h-5" />
                    <span className="font-medium">Stock updated for {form.items?.length || 0} item(s).</span>
                  </div>
                  {receiveResult.notifications.length === 0 ? (
                    <p className="text-sm text-slate-500">No waiting-parts jobs matched or had auto-notify enabled.</p>
                  ) : (
                    <div className="space-y-3">
                      <p className="text-sm font-medium text-slate-700">{receiveResult.notifications.length} customer notification(s):</p>
                      {receiveResult.notifications.map((n, i) => (
                        <div key={i} className="border border-slate-200 rounded-lg p-3 space-y-1 text-sm">
                          <div className="flex items-center gap-2">
                            {n.email ? <Mail className="w-4 h-4 text-green-500" /> : <AlertTriangle className="w-4 h-4 text-amber-500" />}
                            <span className="font-medium">{n.job.customer_name || 'Unknown'}</span>
                            <span className="text-slate-400">— {n.job.title}</span>
                          </div>
                          {n.email ? (
                            <p className="text-green-600 text-xs">Email sent to {n.email}</p>
                          ) : (
                            <p className="text-amber-600 text-xs">No email — manual contact needed</p>
                          )}
                          {n.message && (
                            <pre className="text-xs text-slate-600 bg-slate-50 p-2 rounded whitespace-pre-wrap font-sans mt-1">{n.message}</pre>
                          )}
                        </div>
                      ))}
                    </div>
                  )}
                </TabsContent>
              )}
            </Tabs>
          </div>

          <DialogFooter className="pt-3 border-t border-slate-100 gap-2 flex-wrap">
            <DialogClose asChild><Button variant="outline">Close</Button></DialogClose>
            {canReceive && (
              <Button
                onClick={() => setConfirmReceive(true)}
                disabled={isReceiving}
                className="bg-green-600 hover:bg-green-700 text-white gap-2"
              >
                {isReceiving ? <Loader2 className="w-4 h-4 animate-spin" /> : <PackageCheck className="w-4 h-4" />}
                Mark as Received
              </Button>
            )}
            <Button onClick={handleSave} disabled={isSaving || !form.supplier} className="bg-blue-600 hover:bg-blue-700 text-white">
              {isSaving ? 'Saving…' : isNew ? 'Create PO' : 'Save Changes'}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      <AlertDialog open={confirmReceive} onOpenChange={setConfirmReceive}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Mark as Received?</AlertDialogTitle>
            <AlertDialogDescription>
              This will add stock to all matched inventory items, create new items for unmatched lines, and send notifications to any customers waiting on these parts.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Cancel</AlertDialogCancel>
            <AlertDialogAction onClick={handleReceive} className="bg-green-600 hover:bg-green-700 text-white">
              Yes, receive it
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </>
  );
}
```

# #src/components/purchase/PurchaseStatusBadge.jsx
```jsx
import React from 'react';
import { Badge } from '@/components/ui/badge';

export const PURCHASE_STATUS_CONFIG = {
  in_queue:                    { label: 'In Queue',                color: 'bg-slate-100 text-slate-700' },
  assessing:                   { label: 'Assessing',               color: 'bg-blue-100 text-blue-700' },
  declined:                    { label: 'Declined',                color: 'bg-red-100 text-red-700' },
  approved_waiting_on_response:{ label: 'Approved — Waiting',      color: 'bg-yellow-100 text-yellow-700' },
  resolved:                    { label: 'Resolved',                color: 'bg-green-100 text-green-700' },
};

export default function PurchaseStatusBadge({ status }) {
  const cfg = PURCHASE_STATUS_CONFIG[status] || { label: status || 'Unknown', color: 'bg-slate-100 text-slate-700' };
  return <Badge className={`${cfg.color} text-xs whitespace-nowrap`}>{cfg.label}</Badge>;
}
```

# #src/components/purchase/PurchaseFormModal.jsx
```jsx
import React, { useState, useEffect } from 'react';
import { base44 } from '@/api/base44Client';
import { useCompany } from '@/context/CompanyContext';
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogFooter, DialogClose } from '@/components/ui/dialog';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';
import { Label } from '@/components/ui/label';
import { Badge } from '@/components/ui/badge';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import { Sparkles, Loader2, AlertTriangle, CheckCircle2, RotateCw } from 'lucide-react';
import PurchaseStatusBadge, { PURCHASE_STATUS_CONFIG } from './PurchaseStatusBadge';
import { format } from 'date-fns';

const CustomerPurchase = base44.entities.CustomerPurchase;
const Customer = base44.entities.Customer;

const EMPTY = {
  customer_name: '', customer_contact: '',
  device_model: '', brand: '', device_type: 'Phone',
  serial_number: '', condition_notes: '', intake_raw: '',
  ai_parsed: false, ai_assessment: '', ai_estimated_value: null, ai_estimated_resale: null,
  offer_price: null, is_lost_goods: false,
  status: 'in_queue', resolution: '', resale_price: null,
  tags: [], notes: '',
};

const STATUS_FLOW = ['in_queue', 'assessing', 'approved_waiting_on_response', 'declined', 'resolved'];
const RESOLUTIONS = [
  { value: 'purchased', label: 'Purchased from customer' },
  { value: 'resold', label: 'Resold to next customer' },
  { value: 'returned', label: 'Returned to customer' },
  { value: 'cancelled', label: 'Cancelled' },
];

export default function PurchaseFormModal({ isOpen, purchase, onClose, onSave }) {
  const { activeCompany } = useCompany();
  const [form, setForm] = useState(EMPTY);
  const [isAssessing, setIsAssessing] = useState(false);
  const [isSaving, setIsSaving] = useState(false);

  useEffect(() => {
    if (isOpen) setForm({ ...EMPTY, ...(purchase || {}) });
  }, [isOpen, purchase]);

  const set = (f, v) => setForm(p => ({ ...p, [f]: v }));

  // ── AI Assessment ────────────────────────────────────────────────
  // AI NEVER returns 0 — lost-goods (0€) is a manual-only designation.
  const handleAssess = async () => {
    const context = [
      form.device_model && `Device: ${form.brand || ''} ${form.device_model}`.trim(),
      form.device_type && `Type: ${form.device_type}`,
      form.serial_number && `Serial/IMEI: ${form.serial_number}`,
      form.condition_notes && `Condition notes: ${form.condition_notes}`,
      form.intake_raw && `Raw intake: ${form.intake_raw}`,
    ].filter(Boolean).join('\n');

    if (!context.trim()) return;
    setIsAssessing(true);
    try {
      const result = await base44.integrations.Core.InvokeLLM({
        prompt: `You are a device trade-in assessor for a repair shop. Given the device details and condition, produce an assessment and pricing estimate.

${context}

Return:
- device_model: confirmed/normalized full device model
- brand: confirmed brand
- device_type: one of Phone, Laptop, Tablet, Desktop, Other
- ai_assessment: a 1-2 sentence condition summary (be honest about damage)
- ai_estimated_value: fair trade-in value in EUR the shop should offer the customer. THIS MUST ALWAYS BE A POSITIVE NUMBER GREATER THAN 0 (minimum 5). Never return 0 — a 0-value designation is a manual staff decision for lost goods, not an AI output.
- ai_estimated_resale: suggested resale price to the next customer, higher than the trade-in value.
- tags: array of relevant tags (e.g. ["cracked screen", "trade-in", "resale"])

Return JSON only.`,
        response_json_schema: {
          type: 'object',
          properties: {
            device_model: { type: 'string' },
            brand: { type: 'string' },
            device_type: { type: 'string' },
            ai_assessment: { type: 'string' },
            ai_estimated_value: { type: 'number' },
            ai_estimated_resale: { type: 'number' },
            tags: { type: 'array', items: { type: 'string' } },
          }
        }
      });

      setForm(p => ({
        ...p,
        device_model: result.device_model || p.device_model,
        brand: result.brand || p.brand,
        device_type: result.device_type || p.device_type,
        ai_assessment: result.ai_assessment || p.ai_assessment,
        ai_estimated_value: result.ai_estimated_value ?? p.ai_estimated_value,
        ai_estimated_resale: result.ai_estimated_resale ?? p.ai_estimated_resale,
        tags: result.tags?.length ? result.tags : p.tags,
        ai_parsed: true,
        // Pre-fill offer with the AI estimate (still adjustable; only manual 0 triggers lost goods)
        offer_price: p.offer_price == null ? result.ai_estimated_value : p.offer_price,
        status: p.status === 'in_queue' ? 'assessing' : p.status,
      }));
    } catch (e) {
      console.error('AI assessment failed:', e);
    }
    setIsAssessing(false);
  };

  // ── Offer price change — 0€ = lost goods (manual only) ──────────
  const handleOfferChange = (v) => {
    const num = v === '' ? null : Number(v);
    set('offer_price', num);
    set('is_lost_goods', num === 0);
  };

  const handleStatusChange = (newStatus) => {
    set('status', newStatus);
    if (newStatus !== 'resolved') set('resolution', '');
  };

  // ── Save ─────────────────────────────────────────────────────────
  const handleSave = async () => {
    if (!form.device_model && !form.intake_raw) return;
    setIsSaving(true);
    try {
      // Find or create customer
      let customer = null;
      if (form.customer_name && activeCompany) {
        const existing = await Customer.filter({ company_id: activeCompany.id, name: form.customer_name });
        if (existing.length > 0) {
          customer = existing[0];
          if (form.customer_contact && !customer.phone && !customer.email) {
            await Customer.update(customer.id, form.customer_contact.includes('@') ? { email: form.customer_contact } : { phone: form.customer_contact });
          }
        } else {
          customer = await Customer.create({
            company_id: activeCompany.id,
            name: form.customer_name,
            ...(form.customer_contact ? (form.customer_contact.includes('@') ? { email: form.customer_contact } : { phone: form.customer_contact }) : {}),
          });
        }
      }

      const payload = {
        ...form,
        company_id: activeCompany?.id || null,
        customer_id: customer?.id || null,
        offer_price: form.offer_price == null ? null : Number(form.offer_price),
        ai_estimated_value: form.ai_estimated_value == null ? null : Number(form.ai_estimated_value),
        ai_estimated_resale: form.ai_estimated_resale == null ? null : Number(form.ai_estimated_resale),
        resale_price: form.resale_price == null ? null : Number(form.resale_price),
        is_lost_goods: form.offer_price === 0,
      };

      if (purchase?.id) {
        await CustomerPurchase.update(purchase.id, payload);
      } else {
        await CustomerPurchase.create(payload);
      }
      onSave();
    } catch (e) {
      console.error('Save trade-in failed:', e);
    }
    setIsSaving(false);
  };

  const isNew = !purchase?.id;
  const canSave = !!(form.device_model || form.intake_raw);

  return (
    <Dialog open={isOpen} onOpenChange={onClose}>
      <DialogContent className="sm:max-w-2xl bg-white max-h-[92vh] overflow-y-auto">
        <DialogHeader>
          <div className="flex items-center gap-3 flex-wrap">
            <DialogTitle className="text-xl font-bold text-slate-800">
              {isNew ? 'New Trade-In' : `Trade-In · ${form.device_model || 'Device'}`}
            </DialogTitle>
            {!isNew && <PurchaseStatusBadge status={form.status} />}
            {form.ai_parsed && <Badge className="bg-purple-100 text-purple-700 text-xs gap-1"><Sparkles className="w-3 h-3" />AI Assessed</Badge>}
            {form.is_lost_goods && <Badge className="bg-amber-100 text-amber-800 text-xs gap-1"><AlertTriangle className="w-3 h-3" />Lost Goods</Badge>}
          </div>
        </DialogHeader>

        <div className="space-y-5 py-2">
          {/* ── Intake ── */}
          <div className="grid grid-cols-2 gap-4">
            <div className="space-y-1">
              <Label>Customer Name</Label>
              <Input value={form.customer_name || ''} onChange={e => set('customer_name', e.target.value)} placeholder="John Smith" />
            </div>
            <div className="space-y-1">
              <Label>Phone or Email</Label>
              <Input value={form.customer_contact || ''} onChange={e => set('customer_contact', e.target.value)} placeholder="0766… or email" />
            </div>
          </div>

          <div className="grid grid-cols-3 gap-4">
            <div className="space-y-1 col-span-2">
              <Label>Device Model</Label>
              <Input value={form.device_model || ''} onChange={e => set('device_model', e.target.value)} placeholder="iPhone 15 Pro Max" />
            </div>
            <div className="space-y-1">
              <Label>Type</Label>
              <Select value={form.device_type || 'Phone'} onValueChange={v => set('device_type', v)}>
                <SelectTrigger><SelectValue /></SelectTrigger>
                <SelectContent>
                  {['Phone', 'Laptop', 'Tablet', 'Desktop', 'Other'].map(t => <SelectItem key={t} value={t}>{t}</SelectItem>)}
                </SelectContent>
              </Select>
            </div>
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div className="space-y-1">
              <Label>Brand</Label>
              <Input value={form.brand || ''} onChange={e => set('brand', e.target.value)} placeholder="Apple" />
            </div>
            <div className="space-y-1">
              <Label>Serial / IMEI <span className="text-slate-400 font-normal">(serialized)</span></Label>
              <Input value={form.serial_number || ''} onChange={e => set('serial_number', e.target.value)} placeholder="353…  /  IMEI" className="font-mono text-sm" />
            </div>
          </div>

          <div className="space-y-1">
            <Label>Condition Notes / Raw Intake</Label>
            <Textarea
              value={form.condition_notes || ''}
              onChange={e => set('condition_notes', e.target.value)}
              rows={3}
              placeholder="e.g. Cracked screen, battery degraded, touch works. Or paste the customer's description."
            />
          </div>

          {/* ── AI Assess ── */}
          <div className="rounded-xl border border-slate-200 bg-slate-50 p-4 space-y-3">
            <div className="flex items-center justify-between">
              <p className="text-sm font-semibold text-slate-700 flex items-center gap-1.5"><Sparkles className="w-4 h-4 text-purple-500" /> AI Assessment</p>
              <Button size="sm" variant="outline" onClick={handleAssess} disabled={isAssessing || !form.device_model && !form.intake_raw && !form.condition_notes} className="gap-1">
                {isAssessing ? <Loader2 className="w-3.5 h-3.5 animate-spin" /> : <Sparkles className="w-3.5 h-3.5" />}
                {form.ai_parsed ? 'Re-assess' : 'Assess'}
              </Button>
            </div>
            {form.ai_parsed ? (
              <div className="space-y-2">
                <p className="text-sm text-slate-700 bg-white rounded-lg p-3 border border-slate-100">{form.ai_assessment || '—'}</p>
                <div className="grid grid-cols-2 gap-3">
                  <div className="bg-white rounded-lg p-3 border border-slate-100">
                    <p className="text-xs text-slate-400 mb-0.5">Est. Trade-in Value</p>
                    <p className="text-lg font-bold text-blue-700">€{(form.ai_estimated_value || 0).toFixed(0)}</p>
                  </div>
                  <div className="bg-white rounded-lg p-3 border border-slate-100">
                    <p className="text-xs text-slate-400 mb-0.5">Est. Resale Price</p>
                    <p className="text-lg font-bold text-green-700">€{(form.ai_estimated_resale || 0).toFixed(0)}</p>
                  </div>
                </div>
              </div>
            ) : (
              <p className="text-xs text-slate-400">Run AI to assess condition and estimate a trade-in value. AI never assigns a 0€ value — lost goods is set manually below.</p>
            )}
          </div>

          {/* ── Offer / Lost Goods ── */}
          <div className="grid grid-cols-2 gap-4">
            <div className="space-y-1">
              <Label>Offer to Customer (€)</Label>
              <Input
                type="number"
                min={0}
                value={form.offer_price == null ? '' : form.offer_price}
                onChange={e => handleOfferChange(e.target.value)}
                placeholder="0 for lost goods"
              />
              <p className="text-xs text-slate-400">Enter 0 to mark as lost goods (manual only).</p>
            </div>
            <div className="space-y-1">
              <Label>Status</Label>
              <Select value={form.status} onValueChange={handleStatusChange}>
                <SelectTrigger><SelectValue /></SelectTrigger>
                <SelectContent>
                  {STATUS_FLOW.map(s => <SelectItem key={s} value={s}>{PURCHASE_STATUS_CONFIG[s]?.label || s}</SelectItem>)}
                </SelectContent>
              </Select>
            </div>
          </div>

          {/* Lost goods banner */}
          {form.is_lost_goods && (
            <div className="flex items-start gap-2 rounded-lg bg-amber-50 border border-amber-200 p-3 text-amber-800 text-sm">
              <AlertTriangle className="w-4 h-4 mt-0.5 flex-shrink-0" />
              <div>
                <p className="font-semibold">Lost Goods (0€ offer)</p>
                <p className="text-xs">This trade-in is claimable as lost goods. This designation is only available via manual entry — never from AI assessment.</p>
              </div>
            </div>
          )}

          {/* Status flow quick buttons */}
          <div className="flex flex-wrap gap-2">
            {STATUS_FLOW.map(s => (
              <button
                key={s}
                type="button"
                onClick={() => handleStatusChange(s)}
                className={`px-3 py-1.5 rounded-full text-xs font-medium border transition-all ${form.status === s ? (PURCHASE_STATUS_CONFIG[s]?.color || '') + ' border-current ring-2 ring-offset-1 ring-current/30' : 'bg-slate-50 text-slate-500 border-slate-200 hover:bg-slate-100'}`}
              >
                {PURCHASE_STATUS_CONFIG[s]?.label || s}
              </button>
            ))}
          </div>

          {/* ── Resolution ── */}
          {form.status === 'resolved' && (
            <div className="grid grid-cols-2 gap-4 rounded-xl border border-green-200 bg-green-50/50 p-4">
              <div className="space-y-1">
                <Label>Resolution</Label>
                <Select value={form.resolution || ''} onValueChange={v => set('resolution', v)}>
                  <SelectTrigger><SelectValue placeholder="Select…" /></SelectTrigger>
                  <SelectContent>
                    {RESOLUTIONS.map(r => <SelectItem key={r.value} value={r.value}>{r.label}</SelectItem>)}
                  </SelectContent>
                </Select>
              </div>
              <div className="space-y-1">
                <Label>Resale Price (€) <span className="text-slate-400 font-normal">(if resold)</span></Label>
                <Input type="number" min={0} value={form.resale_price == null ? '' : form.resale_price} onChange={e => set('resale_price', e.target.value === '' ? null : Number(e.target.value))} placeholder="e.g. 450" />
              </div>
            </div>
          )}

          {/* Notes */}
          <div className="space-y-1">
            <Label>Internal Notes</Label>
            <Textarea value={form.notes || ''} onChange={e => set('notes', e.target.value)} rows={2} placeholder="Internal notes…" />
          </div>
        </div>

        <DialogFooter className="pt-3 border-t border-slate-100">
          <DialogClose asChild><Button variant="outline">Cancel</Button></DialogClose>
          <Button onClick={handleSave} disabled={isSaving || !canSave} className="bg-blue-600 hover:bg-blue-700 text-white">
            {isSaving ? <><Loader2 className="w-4 h-4 mr-1 animate-spin" /> Saving…</> : isNew ? 'Create Trade-In' : 'Save Changes'}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
```

# #src/components/settings/SupplierManager.jsx
```jsx
import React, { useState, useEffect } from 'react';
import { base44 } from '@/api/base44Client';
import { useCompany } from '@/context/CompanyContext';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Textarea } from '@/components/ui/textarea';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogFooter, DialogClose } from '@/components/ui/dialog';
import { Switch } from '@/components/ui/switch';
import { Plus, Edit, Trash2, Truck, Mail, Phone, Globe, MapPin } from 'lucide-react';

const Supplier = base44.entities.Supplier;

const EMPTY = { name: '', contact_name: '', email: '', phone: '', address: '', website: '', notes: '', is_active: true };

export default function SupplierManager() {
  const { activeCompany } = useCompany();
  const [suppliers, setSuppliers] = useState([]);
  const [isLoading, setIsLoading] = useState(true);
  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState(null);
  const [form, setForm] = useState(EMPTY);
  const [isSaving, setIsSaving] = useState(false);

  useEffect(() => { load(); }, [activeCompany]);

  const load = async () => {
    if (!activeCompany) return;
    setIsLoading(true);
    setSuppliers(await Supplier.list('-created_date'));
    setIsLoading(false);
  };

  const openNew = () => { setEditing(null); setForm(EMPTY); setModalOpen(true); };
  const openEdit = (s) => { setEditing(s); setForm({ ...s }); setModalOpen(true); };
  const set = (f, v) => setForm(p => ({ ...p, [f]: v }));

  const handleSave = async () => {
    if (!form.name) return;
    setIsSaving(true);
    const payload = { ...form, company_id: activeCompany?.id };
    if (editing) await Supplier.update(editing.id, payload);
    else await Supplier.create(payload);
    setIsSaving(false);
    setModalOpen(false);
    load();
  };

  const handleDelete = async (id) => {
    await Supplier.delete(id);
    load();
  };

  return (
    <Card className="border-0 shadow-md bg-white">
      <CardHeader className="pb-3 flex flex-row items-center justify-between">
        <CardTitle className="text-base font-bold flex items-center gap-2"><Truck className="w-4 h-4 text-blue-500" /> Suppliers</CardTitle>
        <Button size="sm" onClick={openNew} className="gap-1 bg-blue-600 hover:bg-blue-700 text-white">
          <Plus className="w-3.5 h-3.5" /> Add Supplier
        </Button>
      </CardHeader>
      <CardContent>
        {isLoading ? (
          <div className="space-y-2">{Array(3).fill(0).map((_, i) => <div key={i} className="h-16 bg-slate-100 rounded-lg animate-pulse" />)}</div>
        ) : suppliers.length === 0 ? (
          <div className="text-center py-10 text-slate-400">
            <Truck className="w-10 h-10 mx-auto mb-3 opacity-40" />
            <p>No suppliers yet. Add one to start tracking sources.</p>
          </div>
        ) : (
          <div className="grid sm:grid-cols-2 gap-3">
            {suppliers.map(s => (
              <div key={s.id} className="border border-slate-200 rounded-xl p-4 hover:shadow-sm transition-shadow group">
                <div className="flex items-start justify-between gap-2 mb-2">
                  <div className="min-w-0">
                    <p className="font-semibold text-slate-800 truncate">{s.name}</p>
                    {s.contact_name && <p className="text-xs text-slate-400">{s.contact_name}</p>}
                  </div>
                  <div className="flex gap-1 shrink-0">
                    <Button size="icon" variant="ghost" className="h-7 w-7" onClick={() => openEdit(s)}><Edit className="w-3.5 h-3.5" /></Button>
                    <Button size="icon" variant="ghost" className="h-7 w-7 text-red-400 hover:text-red-600" onClick={() => handleDelete(s.id)}><Trash2 className="w-3.5 h-3.5" /></Button>
                  </div>
                </div>
                <div className="space-y-1 text-xs text-slate-500">
                  {s.email && <p className="flex items-center gap-1.5"><Mail className="w-3 h-3" /> {s.email}</p>}
                  {s.phone && <p className="flex items-center gap-1.5"><Phone className="w-3 h-3" /> {s.phone}</p>}
                  {s.website && <p className="flex items-center gap-1.5"><Globe className="w-3 h-3" /> {s.website}</p>}
                  {s.address && <p className="flex items-center gap-1.5"><MapPin className="w-3 h-3" /> {s.address}</p>}
                </div>
                {!s.is_active && <Badge variant="outline" className="text-xs text-slate-400 mt-2">Inactive</Badge>}
              </div>
            ))}
          </div>
        )}
      </CardContent>

      <Dialog open={modalOpen} onOpenChange={setModalOpen}>
        <DialogContent className="sm:max-w-lg bg-white">
          <DialogHeader>
            <DialogTitle>{editing ? 'Edit Supplier' : 'New Supplier'}</DialogTitle>
          </DialogHeader>
          <div className="space-y-4 py-2">
            <div className="space-y-1">
              <Label>Supplier Name <span className="text-red-500">*</span></Label>
              <Input value={form.name} onChange={e => set('name', e.target.value)} placeholder="Acme Parts Co." />
            </div>
            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-1">
                <Label>Contact Name</Label>
                <Input value={form.contact_name || ''} onChange={e => set('contact_name', e.target.value)} />
              </div>
              <div className="space-y-1">
                <Label>Phone</Label>
                <Input value={form.phone || ''} onChange={e => set('phone', e.target.value)} />
              </div>
            </div>
            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-1">
                <Label>Email</Label>
                <Input type="email" value={form.email || ''} onChange={e => set('email', e.target.value)} />
              </div>
              <div className="space-y-1">
                <Label>Website</Label>
                <Input value={form.website || ''} onChange={e => set('website', e.target.value)} placeholder="acme.com" />
              </div>
            </div>
            <div className="space-y-1">
              <Label>Address</Label>
              <Input value={form.address || ''} onChange={e => set('address', e.target.value)} />
            </div>
            <div className="space-y-1">
              <Label>Notes</Label>
              <Textarea value={form.notes || ''} onChange={e => set('notes', e.target.value)} rows={2} />
            </div>
            <div className="flex items-center gap-3">
              <Switch checked={form.is_active} onCheckedChange={v => set('is_active', v)} />
              <Label>Active</Label>
            </div>
          </div>
          <DialogFooter>
            <DialogClose asChild><Button variant="outline">Cancel</Button></DialogClose>
            <Button onClick={handleSave} disabled={isSaving || !form.name} className="bg-blue-600 hover:bg-blue-700 text-white">
              {isSaving ? 'Saving…' : 'Save Supplier'}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </Card>
  );
}
``