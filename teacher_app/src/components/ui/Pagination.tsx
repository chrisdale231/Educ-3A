import React from 'react';
import {StyleSheet,Text,View} from 'react-native';
import {sharedStyles} from '../../theme/sharedStyles';
import {Button} from './Button';
import {Select} from './Dropdown';

export function Pagination({total,page,pageCount,rowsPerPage,onPageChange,onRowsPerPageChange}:{
  total:number;page:number;pageCount:number;rowsPerPage:number;
  onPageChange:(page:number)=>void;onRowsPerPageChange:(rows:number)=>void;
}) {
  return (
    <View style={S.pagination}>
      <Text style={S.muted}>
        Showing {total?page*rowsPerPage+1:0}–{Math.min(total,(page+1)*rowsPerPage)} of {total}
      </Text>
      <View style={S.inline}>
        <Button label="‹" onPress={page>0?()=>onPageChange(page-1):undefined}/>
        <Text style={S.smallBold}>{page+1} / {pageCount}</Text>
        <Button label="›" onPress={page<pageCount-1?()=>onPageChange(page+1):undefined}/>
        <Select value={String(rowsPerPage)} options={['10','20','50']} width={76}
          onChange={value=>{onRowsPerPageChange(Number(value));onPageChange(0);}}/>
      </View>
    </View>
  );
}

const S = {...sharedStyles,...StyleSheet.create({
  pagination:{flexDirection:'row',alignItems:'center',justifyContent:'space-between',marginTop:7},
})};
