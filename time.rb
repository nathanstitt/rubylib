require 'parsedate'

class Time
   def Time.parse(str)
     self.local(*ParseDate.better(str))
   end
end

module ParseDate
   def ParseDate.better(str)
     result = ParseDate.parsedate(str).map { |x| x.nil? ? 0 : x}
     result[0..-2]
   end
end
