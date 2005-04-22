
module NAS

module Error


def Error::Log( type, msg )
    DB.instance.exec( "insert into error_log ( type,message ) values ( #{DB.quote(type)},#{DB.quote(msg)} )" )
end

class Std < RuntimeError
    attr_reader :user_msg, :system_msg, :stack

    
    def initialize( user, system )
	@user_msg = user
	@stack=caller
	@system_msg = system
    end
    
    def to_s
	'User Msg: ' << @user_msg.to_s << '  System Msg: ' << @system_msg.to_s
    end
end

class Logic < Std
    def initialize( msg )
	super( 'Programming error encounted',msg )
    end
end

class DB < Std
    def initialize( sql,obj_type )
	super( 'Programming error encounted', "#{class} #{obj_type}" )
    end
end

class NotFound < Std
    attr_reader :page
    def initialize( shown, absolute )
	super( "Can not find page #{shown}", absolute )
    end
end

class AccessDenied < Std
    attr_reader :user, :role
    def initialize( role, user=$u )
	@user=user
	@role=role
	super( "Your account lacks role: #{role.name}, therefore you may not access this area", "#{user} lacks role #{role.name}" )
    end
end


class TemplateOutput < Std
    attr_reader :file, :exception
    def initialize( file, exception )
	super( "An error occued while proccessing the file", "#{file}, #{exception}" )
	@file = file
	@exception = exception
    end
end


class CorpListDenied < Std
    attr_reader :sku
    def initialize( sku,user )
	super("Cannot order #{sku.code} because it is not on your organization's approved list, or becouse you have ordered too many of the item.", "#{user.code} denied #{sku.code} becouse on list #{user.corp_member_acct.name}" )
	@sku = sku
	@user=user
    end
end
 

end # module Error

end # module nas
