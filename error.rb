

class Error < Exception
    attr_reader :user_msg, :system_msg

    alias :to_s :message
    def initialize( user, system )
	@user_msg = user_msg
	@system_msg = system_msg
    end

    def to_s
	'User Msg: ' + @user_msg + ' ;  System Msg: ' + @system_msg
    end

    def message
	to_s
    end
end
