
require 'test/unit'
require 'nas/db/row'

class TEST_table

    DB_TABLE = 'test'
    DB_SEQ = 'test_seq'
    DB_FIELDS=Array['id','test1','test2','test3']
    include NAS::DB::Row
    
    def initialize( var )
	initialize_vars( var )
    end
    

end

class DB_Row_test < Test::Unit::TestCase
    def setup
	NAS::DB.instance.exec( 'create sequence test_seq');
	NAS::DB.instance.exec( 'create table test ( id int default nextval(\'test_seq\'),test1 numeric, test2 text,test3 int )');
    end

    def teardown
	NAS::DB.instance.exec( 'drop table test' )
	NAS::DB.instance.exec( 'drop  sequence test_seq')
    end

    def test_new_row
	h = Hash.new;
	h['test1'] = 23.21
	h['test2'] = 'test \'string'
	h['test3'] = 49
	t = TEST_table.new( h )
 	assert_equal( t.test1, 23.21 )
 	assert_equal( t.test2, 'test \'string' )
 	assert_equal( t.test3, 49 )
 	assert_equal( t.db_pk,1 )
    end


    def test_access_row
        h = Hash.new;
        h['test1'] = 23.21
        h['test2'] = 'test \'string'
        h['test3'] = 49
        t1 = TEST_table.new( h )
        t2 = TEST_table.new( t1.db_pk )
        assert_equal( t1.db_pk, t2.db_pk )
     end

    
    def test_types
        h = Hash.new;
        h['test1'] = Money.new(23.21)
        h['test2'] = 'test \'string'
        h['test3'] = 49
        t1 = TEST_table.new( h )

        t2 = TEST_table.new( t1.db_pk )

        assert_equal( t1.db_pk, t2.db_pk )
        assert_equal( t1.db_pk.class, t2.db_pk.class )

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
        t1 = TEST_table.new( h )

        t = TEST_table.new( t1.db_pk )
       
        t.test1 = Money.new(234.21)
        t.test2 = 'Darkness obscures the face of the earth.'
        t.test3 = 198

        t3 = TEST_table.new( t.db_pk )

	m1 = Money.new(234.21)
	m2 = Money.new(234.21)
        assert_equal( m1 , m2 )
        assert_equal( t3.test1 , m1 )
        assert_equal( t3.test2 , 'Darkness obscures the face of the earth.' )
        assert_equal( t3.test3 , 198 )

    end
end

__END__

