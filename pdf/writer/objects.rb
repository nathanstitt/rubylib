module PDF
  class Writer
    class WriterObject
      def initialize(parent)
        @parent = parent
        @id = @parent.generate_id
        @parent.objects << self
      end
      
      attr_reader :id
    end

    class ExternalObject < WriterObject; end
  end
end
