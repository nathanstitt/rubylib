#!/usr/bin/ruby


require 'test/unit'
require 'nas/dbtables/dbtables'


require 'nas/customer'


c=NAS::Customer.new( 8081 )

__END__

class Foo < DBTables::Test
    def initialize( vars )
	super(vars)
    end
end

class DB_Row_test < Test::Unit::TestCase
    def setup
	begin
	    NAS::DB.instance.exec( 'create sequence test_seq');
	    NAS::DB.instance.exec( 'create table test ( id int default nextval(\'test_seq\') primary key,test1 numeric, test2 text,test3 int )');
	    rescue Exception
	    end
    end

#     def teardown
# 	NAS::DB.instance.exec( 'drop table test' )
# 	NAS::DB.instance.exec( 'drop  sequence test_seq')
#     end


    def test_all
	h = Hash.new;
	h['test1'] = 23.21
	h['test2'] = 'test \'string'
	h['test3'] = 49
	t=DBTables::Test.new( h )
	recs = DBTables::Test.all
	assert_equal( true, recs.size>1 )
    end


    def test_matching_sql
	h = Hash.new;
	h['test1'] = 23.21
	h['test2'] = 'test \'string'
	h['test3'] = 49
	t=DBTables::Test.new( h )
	recs = DBTables::Test.matching_sql( 'test1 = 23.21 limit 1' )
	assert_equal( 1, recs.size )
    end

    def test_new_row
	h = Hash.new;
	h['test1'] = 23.21
	h['test2'] = 'test \'string'
	h['test3'] = 49
	t=DBTables::Test.new( h )
 	assert_equal( t.test1, 23.21 )
 	assert_equal( t.test2, 'test \'string' )
 	assert_equal( t.test3, 49 )
 	assert_equal( t.has_pk?,true )
    end


    def test_access_row
        h = Hash.new;
        h['test1'] = 23.21
        h['test2'] = 'test \'string'
        h['test3'] = 49
        t1 = DBTables::Test.new( h )

        t2 = DBTables::Test.new( t1.pk )
        assert_equal( t1.pk, t2.pk )
     end

    
    def test_types
        h = Hash.new;
        h['test1'] = Money.new(23.21)
        h['test2'] = 'test \'string'
        h['test3'] = 49
        t1 = DBTables::Test.new( h )

        t2 = DBTables::Test.new( t1.pk )

        assert_equal( t1.pk, t2.pk )
        assert_equal( t1.pk.class, t2.pk.class )

        assert_equal( t1.test1, t2.test1 )
        assert_equal( t1.test1.class, t2.test1.class )

        assert_equal( t1.test2.class, t2.test2.class )
        assert_equal( t1.test2, t2.test2 )

        assert_equal( t1.test3.class, t2.test3.class )
        assert_equal( t1.test3, t2.test3 )
    end


    def test_attrib_mod
        h = Hash.new;
        h['test1'] = Money.new(234.21)
        h['test2'] = 'test \'string'
        h['test3'] = 49
        t1 = DBTables::Test.new( h )

        t = DBTables::Test.new( t1.pk )
       
        t.test1 = Money.new(234.21)
        t.test2 = 'Darkness obscures the face of the earth.'
        t.test3 = 198

        t3 = DBTables::Test.new( t.pk )

	m1 = Money.new(234.21)
	m2 = Money.new(234.21)
        assert_equal( m1 , m2 )
        assert_equal( t3.test1 , m1 )
        assert_equal( t3.test2 , 'Darkness obscures the face of the earth.' )
        assert_equal( t3.test3 , 198 )

    end
end

__END__

