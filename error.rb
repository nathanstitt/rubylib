
module NAS

class Error < Exception
    attr_reader :user_msg, :system_msg

    alias :to_s :message
    def initialize( user, system )
	@user_msg = user
	@system_msg = system
    end

    def to_s
	'User Msg: ' << @user_msg.to_s << '  System Msg: ' << @system_msg.to_s
    end

    def message
	to_s
    end
end

end # module nas
