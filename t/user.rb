#!/usr/bin/ruby

require 'test/unit'
require 'nas/user'

class USER_test < Test::Unit::TestCase


#     def setup
# 	clear
#     end


#     def teardown
# 	clear
#     end


#     def clear
# 	NAS::DB.instance.exec('delete from users')
# 	NAS::DB.instance.exec("insert into users (id,email,login,password,customer_id) values (1,'foo@here.com','nas','$1$YVLI8WRS$ncMLcRpp0q9ysRXq2QuS11'," + NAS::Customer.find('ABBOTT').db_pk.to_s + ')')
# 	NAS::DB.instance.exec('delete from roles where id>7')
#     end

#     def test_user
# 	u = NAS::User.load( 1 )
# 	assert_equal( 1, u.db_pk )
#     end


    def test_users_roles
	u = NAS::User.find( 'nathan' )
	assert_equal( 23, u.pk )

# 	r = NAS::User::Role.load( Hash[ 'name','foo','description','a foo foo birdy' ] )
# 	u.add_role( r )
# 	u2 = NAS::User.load( 1 )
# 	assert_equal( 1, u2.roles.length )

    end



#     def test_password 
# 	u = NAS::User.load( 1 )
# 	u.password = 'foo'

# 	u2 = NAS::User.login( u.login,u.password,'arandomstring')

# 	assert_not_nil( u2 )

# 	u3 = NAS::User.login( u.login,'wrongpassword','arandomstring')
# 	assert_equal( NAS::User::ANON_USER, u3 )
#     end

end

if __FILE__ == $0
    
end
