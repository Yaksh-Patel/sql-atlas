import { describe, expect, it } from 'vitest';
import { isNumericType, shortType, typeName } from './pgtypes';

describe('pgtypes', () => {
	it('shortens long type names for display', () => {
		expect(shortType('timestamp without time zone')).toBe('timestamp');
		expect(shortType('timestamp(3) with time zone')).toBe('timestamptz(3)');
		expect(shortType('character varying(40)')).toBe('varchar(40)');
		expect(shortType('double precision')).toBe('float8');
		expect(shortType('numeric(10,2)')).toBe('numeric(10,2)');
	});

	it('knows numeric OIDs and names', () => {
		expect([20, 21, 23, 700, 701, 1700].every(isNumericType)).toBe(true);
		expect(isNumericType(25)).toBe(false);
		expect(typeName(1082)).toBe('date');
	});
});
