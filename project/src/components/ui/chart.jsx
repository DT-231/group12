"use client"

import * as React from "react"
import { ResponsiveContainer } from "recharts"

import { cn } from "@/lib/utils"

// Simple chart container for recharts
const ChartContainer = React.forwardRef(({ className, children, config, ...props }, ref) => {
  return (
    <div
      ref={ref}
      className={cn("flex aspect-video justify-center text-xs", className)}
      {...props}
    >
      <ResponsiveContainer width="100%" height="100%">
        {children}
      </ResponsiveContainer>
    </div>
  )
})
ChartContainer.displayName = "ChartContainer"

// Simple tooltip content component
const ChartTooltipContent = React.forwardRef(
  ({ active, payload, label, className, ...props }, ref) => {
    if (!active || !payload || !payload.length) {
      return null
    }

    return (
      <div
        ref={ref}
        className={cn(
          "rounded-lg border bg-background p-2 shadow-md",
          className
        )}
        {...props}
      >
        <div className="grid gap-2">
          {label && (
            <div className="font-medium">
              {label}
            </div>
          )}
          {payload.map((entry, index) => (
            <div key={index} className="flex items-center gap-2">
              <div
                className="h-2 w-2 rounded-sm"
                style={{ backgroundColor: entry.color }}
              />
              <span className="text-muted-foreground">{entry.name}:</span>
              <span className="font-medium">{entry.value}</span>
            </div>
          ))}
        </div>
      </div>
    )
  }
)
ChartTooltipContent.displayName = "ChartTooltipContent"

// Simple tooltip wrapper (just pass through recharts Tooltip)
const ChartTooltip = ({ content, ...props }) => {
  return React.createElement("Tooltip", { content, ...props })
}

export {
  ChartContainer,
  ChartTooltip,
  ChartTooltipContent,
}