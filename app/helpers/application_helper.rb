module ApplicationHelper
  def t_contract(type)
    {
      'full_time'  => 'Tempo pieno',
      'part_time'  => 'Tempo parziale',
      'contract'   => 'Contratto',
      'permanent'  => 'Indeterminato'
    }[type] || type
  end
end