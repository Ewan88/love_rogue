-- Message System
local Message = {}
Message.__index = Message

function Message.new(maxMessages)
    local self = setmetatable({}, Message)
    self.messages = {}
    self.maxMessages = maxMessages or 5
    return self
end

function Message:add(msg)
    local timestamp = os.date("%H:%M:%S")
    table.insert(self.messages, {text = msg, time = timestamp})
    if #self.messages > self.maxMessages then
        table.remove(self.messages, 1)  -- Remove oldest from beginning
    end
end

function Message:clear()
    self.messages = {}
end

function Message:getAll()
    return self.messages
end

return Message
