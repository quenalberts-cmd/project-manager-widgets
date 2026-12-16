-- Format a native widget text element or the widget layout.
return {
    set = function(elementId, options)
        if not PM.formatting then return false end
        PM.formatting.set(elementId == "layout" and "@layout" or elementId, options)
        return true
    end
}
