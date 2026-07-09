# RepairX — Verbatim Source · Dashboard components (part 3 of 3)

> Each block is the exact contents of the file at the heading path. These are legacy/unused dashboard widgets (the current Dashboard.jsx defines its own inline MetricCard and content); included verbatim for completeness. Recreate by writing each block back to its path.

# #src/components/dashboard/LowStockAlert.jsx
```jsx
import React from 'react';
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { AlertTriangle, Package, ArrowUpRight, Zap } from "lucide-react";
import { Link } from "react-router-dom";
import { createPageUrl } from "@/utils";

export default function LowStockAlert({ items }) {
  if (items.length === 0) {
    return (
      <Card className="shadow-lg border-0 bg-white/80 backdrop-blur-sm">
        <CardHeader className="pb-4">
          <CardTitle className="flex items-center gap-2 text-lg font-bold text-slate-900">
            <AlertTriangle className="w-5 h-5 text-green-500" />
            Stock Status
          </CardTitle>
        </CardHeader>
        <CardContent>
          <div className="text-center py-8">
            <Package className="w-12 h-12 mx-auto text-green-500 mb-4" />
            <p className="text-green-600 font-medium">All items are well stocked!</p>
            <p className="text-slate-500 text-sm mt-1">No immediate restocking needed</p>
          </div>
        </CardContent>
      </Card>
    );
  }

  return (
    <Card className="shadow-lg border-0 bg-gradient-to-r from-red-50 to-orange-50 border-red-100">
      <CardHeader className="pb-4">
        <CardTitle className="flex items-center justify-between text-lg font-bold text-slate-900">
          <div className="flex items-center gap-2">
            <AlertTriangle className="w-5 h-5 text-red-500" />
            Low Stock Alert
          </div>
          <Badge variant="destructive" className="text-xs">
            {items.length} items
          </Badge>
        </CardTitle>
      </CardHeader>
      <CardContent className="space-y-4">
        {items.map((item) => (
          <div key={item.id} className="flex items-center justify-between p-3 bg-white/80 backdrop-blur-sm rounded-xl border border-red-100">
            <div>
              <p className="font-medium text-slate-900 text-sm">{item.name}</p>
              <p className="text-xs text-slate-500">
                Current: {item.current_stock} | Min: {item.min_stock_level}
              </p>
            </div>
            <div className="flex items-center gap-2">
              <Badge variant="outline" className="text-xs bg-red-50 text-red-700 border-red-200">
                {item.current_stock} left
              </Badge>
              <Button size="sm" variant="ghost" className="p-1 h-auto text-blue-500 hover:text-blue-600">
                <ArrowUpRight className="w-3 h-3" />
              </Button>
            </div>
          </div>
        ))}
        
        <div className="pt-2 space-y-2">
          <Link to={createPageUrl("Inventory")} className="block">
            <Button variant="outline" className="w-full gap-2 hover:bg-white">
              <Package className="w-4 h-4" />
              View Inventory
            </Button>
          </Link>
          <Button className="w-full gap-2 bg-gradient-to-r from-green-500 to-green-600 hover:from-green-600 hover:to-green-700">
            <Zap className="w-4 h-4" />
            AI Generate PO
          </Button>
        </div>
      </CardContent>
    </Card>
  );
}
```

# #src/components/dashboard/RecentActivity.jsx
```jsx
import React from 'react';
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Clock, Package, ShoppingCart } from "lucide-react";
import { format } from "date-fns";
import { Link } from "react-router-dom";
import { createPageUrl } from "@/utils";

const statusColors = {
  backlog: "bg-slate-100 text-slate-700",
  todo: "bg-blue-100 text-blue-700", 
  in_progress: "bg-yellow-100 text-yellow-700",
  review: "bg-purple-100 text-purple-700",
  done: "bg-green-100 text-green-700",
  draft: "bg-gray-100 text-gray-700",
  sent: "bg-blue-100 text-blue-700",
  received: "bg-green-100 text-green-700"
};

export default function RecentActivity({ repairJobs, purchaseOrders }) {
  const activities = [
    ...(repairJobs || []).map(job => ({
      type: 'repair_job',
      id: job.id,
      title: job.title,
      status: job.status,
      date: job.created_date,
      priority: job.priority,
      icon: Package
    })),
    ...(purchaseOrders || []).map(po => ({
      type: 'purchase_order',
      id: po.id,
      title: `PO ${po.po_number || 'Draft'} - ${po.supplier}`,
      status: po.status,
      date: po.created_date,
      amount: po.total_amount,
      icon: ShoppingCart
    }))
  ].sort((a, b) => new Date(b.date) - new Date(a.date)).slice(0, 8);

  return (
    <Card className="shadow-lg border-0 bg-white/80 backdrop-blur-sm">
      <CardHeader className="pb-4">
        <CardTitle className="flex items-center gap-2 text-xl font-bold text-slate-900">
          <Clock className="w-5 h-5 text-blue-500" />
          Recent Activity
        </CardTitle>
      </CardHeader>
      <CardContent>
        {activities.length > 0 ? (
          <div className="space-y-4">
            {activities.map((activity) => (
              <div key={`${activity.type}-${activity.id}`} 
                   className="flex items-center justify-between p-4 rounded-xl bg-gradient-to-r from-slate-50 to-slate-100 hover:from-blue-50 hover:to-purple-50 transition-all duration-200 border border-slate-100 hover:border-blue-200 group">
                <div className="flex items-center gap-4">
                  <div className="p-2 rounded-lg bg-white shadow-sm group-hover:shadow-md transition-shadow duration-200">
                    <activity.icon className="w-4 h-4 text-slate-600" />
                  </div>
                  <div>
                    <Link 
                      to={createPageUrl(activity.type === 'repair_job' ? 'Kanban' : 'PurchaseOrders')}
                      className="font-medium text-slate-900 hover:text-blue-600 transition-colors duration-200"
                    >
                      {activity.title}
                    </Link>
                    <p className="text-sm text-slate-500">
                      {format(new Date(activity.date), "MMM d, h:mm a")}
                    </p>
                  </div>
                </div>
                <div className="flex items-center gap-3">
                  {activity.priority && (
                    <Badge variant="outline" className="text-xs">
                      {activity.priority}
                    </Badge>
                  )}
                  {activity.amount != null && (
                    <span className="text-sm font-medium text-slate-700">
                      ${activity.amount.toLocaleString()}
                    </span>
                  )}
                  <Badge className={`${statusColors[activity.status]} text-xs`}>
                    {activity.status.replace('_', ' ')}
                  </Badge>
                </div>
              </div>
            ))}
          </div>
        ) : (
          <div className="text-center py-10 text-slate-500">
            <Clock className="mx-auto h-12 w-12 text-slate-400" />
            <p className="mt-4 font-medium">No recent activity</p>
            <p className="text-sm">New repair jobs and purchase orders will appear here.</p>
          </div>
        )}
      </CardContent>
    </Card>
  );
}
```

# #src/components/dashboard/QuickActions.jsx
```jsx
import React from 'react';
import { Button } from "@/components/ui/button";
import { Plus, Upload, Zap, RefreshCw } from "lucide-react";
import { Link } from "react-router-dom";
import { createPageUrl } from "@/utils";

export default function QuickActions({ onRefresh }) {
  return (
    <div className="flex gap-3 flex-wrap">
      <Button
        variant="outline"
        onClick={onRefresh}
        className="gap-2 hover:bg-slate-50"
      >
        <RefreshCw className="w-4 h-4" />
        Refresh
      </Button>
      
      <Link to={createPageUrl("Kanban")}>
        <Button className="gap-2 bg-gradient-to-r from-blue-500 to-blue-600 hover:from-blue-600 hover:to-blue-700">
          <Plus className="w-4 h-4" />
          New Ticket
        </Button>
      </Link>

      <Link to={createPageUrl("PurchaseOrders")}>
        <Button className="gap-2 bg-gradient-to-r from-purple-500 to-purple-600 hover:from-purple-600 hover:to-purple-700">
          <Upload className="w-4 h-4" />
          Upload PO
        </Button>
      </Link>

      <Button className="gap-2 bg-gradient-to-r from-green-500 to-green-600 hover:from-green-600 hover:to-green-700">
        <Zap className="w-4 h-4" />
        AI Suggest
      </Button>
    </div>
  );
}
```

# #src/components/dashboard/MetricCard.jsx
```jsx
import React from 'react';
import { Card, CardContent } from "@/components/ui/card";
import { TrendingUp, TrendingDown } from "lucide-react";

const colorSchemes = {
  blue: {
    bg: "bg-gradient-to-br from-blue-500 to-blue-600",
    accent: "bg-blue-100 text-blue-700",
    light: "from-blue-50 to-cyan-50 border-blue-100"
  },
  green: {
    bg: "bg-gradient-to-br from-green-500 to-green-600",
    accent: "bg-green-100 text-green-700",
    light: "from-green-50 to-emerald-50 border-green-100"
  },
  purple: {
    bg: "bg-gradient-to-br from-purple-500 to-purple-600",
    accent: "bg-purple-100 text-purple-700",
    light: "from-purple-50 to-violet-50 border-purple-100"
  },
  red: {
    bg: "bg-gradient-to-br from-red-500 to-red-600",
    accent: "bg-red-100 text-red-700",
    light: "from-red-50 to-orange-50 border-red-100"
  }
};

export default function MetricCard({ title, value, icon: Icon, color, trend }) {
  const scheme = colorSchemes[color] || colorSchemes.blue;
  const isPositive = trend && (trend.includes('+') || trend.includes('increase') || trend.includes('improvement'));

  return (
    <Card className={`overflow-hidden bg-gradient-to-r ${scheme.light} border shadow-lg hover:shadow-xl transition-all duration-300 group`}>
      <CardContent className="p-6">
        <div className="flex items-start justify-between">
          <div className="flex-1">
            <p className="text-sm font-medium text-slate-600 mb-2">{title}</p>
            <div className="flex items-baseline gap-2">
              <span className="text-2xl md:text-3xl font-bold text-slate-900">
                {value}
              </span>
            </div>
            {trend && (
              <div className="flex items-center gap-1 mt-2">
                {isPositive ? (
                  <TrendingUp className="w-3 h-3 text-green-500" />
                ) : (
                  <TrendingDown className="w-3 h-3 text-red-500" />
                )}
                <span className={`text-xs font-medium ${
                  isPositive ? 'text-green-600' : 'text-red-600'
                }`}>
                  {trend}
                </span>
              </div>
            )}
          </div>
          <div className={`p-3 rounded-xl ${scheme.bg} group-hover:scale-110 transition-transform duration-300`}>
            <Icon className="w-6 h-6 text-white" />
          </div>
        </div>
      </CardContent>
    </Card>
  );
}
```

# #src/components/dashboard/RepairJobOverview.jsx
```jsx
import React from 'react';
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Wrench, TrendingUp, CheckCircle } from "lucide-react";
import { Link } from "react-router-dom";
import { createPageUrl } from "@/utils";

export default function RepairJobOverview({ repairJobs, metrics }) {
  const statusCounts = (repairJobs || []).reduce((acc, job) => {
    acc[job.status] = (acc[job.status] || 0) + 1;
    return acc;
  }, {});

  const statusConfig = [
    { status: 'backlog', label: 'Backlog', color: 'bg-slate-100 text-slate-700' },
    { status: 'todo', label: 'To Do', color: 'bg-blue-100 text-blue-700' },
    { status: 'in_progress', label: 'In Progress', color: 'bg-yellow-100 text-yellow-700' },
    { status: 'review', label: 'Review', color: 'bg-purple-100 text-purple-700' },
    { status: 'done', label: 'Done', color: 'bg-green-100 text-green-700' }
  ];

  const activeJobs = (statusCounts.todo || 0) + (statusCounts.in_progress || 0) + (statusCounts.review || 0);

  return (
    <Card className="shadow-lg border-0 bg-white/80 backdrop-blur-sm">
      <CardHeader className="pb-4">
        <CardTitle className="flex items-center gap-2 text-lg font-bold text-slate-900">
          <Wrench className="w-5 h-5 text-purple-500" />
          Repair Job Overview
        </CardTitle>
      </CardHeader>
      <CardContent className="space-y-6">
        <div className="space-y-3">
          {statusConfig.map(({ status, label, color }) => (
            <div key={status} className="flex items-center justify-between">
              <span className="text-sm font-medium text-slate-600">{label}</span>
              <Badge className={`${color} text-xs min-w-[2rem] justify-center`}>
                {statusCounts[status] || 0}
              </Badge>
            </div>
          ))}
        </div>

        <div className="pt-4 border-t border-slate-100 space-y-3">
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-2">
              <CheckCircle className="w-4 h-4 text-green-500" />
              <span className="text-sm font-medium text-slate-600">Completion Rate</span>
            </div>
            <span className="text-lg font-bold text-green-600">
              {metrics.completionRate.toFixed(1)}%
            </span>
          </div>
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-2">
              <TrendingUp className="w-4 h-4 text-blue-500" />
              <span className="text-sm font-medium text-slate-600">Active Jobs</span>
            </div>
            <span className="text-lg font-bold text-blue-600">
              {activeJobs}
            </span>
          </div>
        </div>
        <Link to={createPageUrl("Kanban")} className="block pt-2">
          <button className="w-full p-3 bg-gradient-to-r from-purple-500 to-purple-600 hover:from-purple-600 hover:to-purple-700 text-white rounded-xl font-medium transition-all duration-200 flex items-center justify-center gap-2">
            <Wrench className="w-4 h-4" />
            Open Kanban Board
          </button>
        </Link>
      </CardContent>
    </Card>
  );
}
``