#!/usr/bin/ruby

require 'nas/money/Money'
require 'test/unit'

class Money_test   < Test::Unit::TestCase

    def setup
	@vals = Array[ -243.02, 34.21, 87.16, 5.44, 582.2, 4.11, 75212.11, 45, 21, 78 ]
    end

    def test_add
	for first_val in @vals 
	    m1 = Money.new( first_val )
	    for sec_val in @vals
		m2 = Money.new( sec_val )
		assert_equal( (m1+m2).to_f.to_s, (first_val.to_f+sec_val.to_f).to_f.to_s, first_val.to_s + '+' + sec_val.to_s )
	    end
	end
    end

    def test_to_s	
	@vals.each{ |val|
	    m=Money.new( val )
	    o=sprintf('%.2f',val.to_f)
	    assert_equal( o,m.to_s )
	}
    end

    def test_sub
	for first_val in @vals 
	    m1 = Money.new( first_val )
	    for sec_val in @vals
		m2 = Money.new( sec_val )
		assert_equal( (m1-m2).to_f.to_s, (first_val-sec_val).to_f.to_s,  first_val.to_s + '-' + sec_val.to_s)
	    end
	end
    end


    def test_mult
	for first_val in @vals 
	    m1 = Money.new( first_val )
	    for sec_val in @vals
		if sec_val < 200
		    m2 = Money.new( sec_val )
		    assert_equal( (m1*sec_val).to_f, sprintf('%.2f',(first_val.*sec_val).to_f).to_f, first_val.to_s + '*' + sec_val.to_s )
		end
	    end
	end
    end



    def test_div
	for first_val in @vals 
	    m1 = Money.new( first_val )
	    for sec_val in @vals
		if sec_val < 200
		    m2 = Money.new( sec_val )
		    assert_equal( (m1/sec_val).to_f,  sprintf('%.2f',first_val.to_f/sec_val.to_f).to_f,  first_val.to_s + '/' + sec_val.to_s )
		end
	    end
	end
    end


    def test_ratio
	for first_val in @vals
	    m1 = Money.new( first_val )
	    m2 = Money.new( first_val.to_f/10.to_f )
	    if m2 > 1 # decimals create small rounding errors
		  assert_equal( m1.ratio( m2 ), 10 )
	    end
	end

    end

    def test_discount
	for first_val in @vals 
	    m1 = Money.new( first_val )
	    for sec_val in @vals
		if sec_val.is_a?( Fixnum ) && sec_val < 100
		    m2=m1.discount(sec_val)
		    assert_equal( m2.to_f,  sprintf('%.2f',( first_val.to_f * ( ( 100-sec_val.to_f ).to_f / 100 )  )).to_f,  first_val.to_f.to_s + ' * .' + ((sec_val - 100)*-1).to_s )
		end
	    end
	end
    end

    def test_lt
	m1 = Money.new( 23.46 )
	m2 = Money.new( 23.45 )
	assert( m2 < m1 )
	m2 = Money.new( 22.45 )
	assert( m2 < m1 )
    end

    def test_gt
	m1 = Money.new( 23.46 )
	m2 = Money.new( 23.45 )
	assert( m1 > m2 )
	m2 = Money.new( 22.45 )
	assert( m1 > m2 )
    end

    def test_lte
	m1 = Money.new( 23.46 )
	m2 = Money.new( 23.46 )
	assert( m2 <= m1 )
	m2 = Money.new( 22.45 )
	assert( m2 < m1 )
    end

    def test_gte
	m1 = Money.new( 23.46 )
	m2 = Money.new( 23.46 )
	assert( m1 >= m2 )
	m2 = Money.new( 22.45 )
	assert( m1 > m2 )
    end

    def test_cmp
	monies = Array.new
	@vals.each{ | val | monies.push( Money.new( val ) ) }
	m = monies.sort
	last_money = monies.shift
	monies.sort.each{ | money |

	    assert( last_money < money, last_money.to_s + ' < ' + money.to_s )
	    last_money = money
	}
    end
end



if __FILE__ == $0

end
