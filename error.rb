
module NAS

module Error
    class Std < RuntimeError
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


class AccessDenied < RuntimeError
    attr_reader :user, :role, :stack
    def initialize( role, user=nil )
	@stack = caller
	@role = role
	if user
	    @user = user
	else
	    @user = $u
	end
    end

    def to_s
	"User #{@user.login} ( #{@user.name} ) lacks role #{@role.name}"
    end
end


class TemplateOutput < RuntimeError
    attr_reader :file, :exception
    def initialize( file, exception )
	@file = file
	@exception = exception
    end

    def to_s
	"File #{@file} could not be processed becouse an exception of type: #{@exception.class.to_s} occured.   #{@exception.to_s}"
    end
end


class CorpListDenied < RuntimeError
    attr_reader :sku, :stack
    def initialize( sku )
	@sku = sku
    end

    def to_s
	"Cannot order #{@sku.code} because it is not on your organization's approved list, or becouse you have ordered too many of the item."
    end
end


end # module Error

end # module nas
