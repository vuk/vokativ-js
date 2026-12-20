import { Vocative } from "../lib/Vocative";

describe('Testing Vocative methods', () => {

	var v: Vocative;

	beforeEach(() => {
        v = new Vocative();
    });

    it('should return latin Vocative', async () => {
        let vocative = await v.make('Vuk');
        expect(vocative).toEqual('Vuče');
        expect(v.getCyrillic()).toBe(false);
    });

    it('should return cyrilic Vocative', async () => {
        let vocative = await v.make('Вук');
        expect(vocative).toEqual('Вуче');
        expect(v.getCyrillic()).toBe(true);
    });

    it('should return cyrilic Vocative buy synchronously', () => {
        let vocative = v.call('Вук');
        expect(vocative).toEqual('Вуче');
        expect(v.getCyrillic()).toBe(true);
    });

    it('should return latin Vocative but synchronously', () => {
        let vocative = v.call('Vuk');
        expect(vocative).toEqual('Vuče');
        expect(v.getCyrillic()).toBe(false);
    });

    it.each([
        ['Љубица', 'Љубице'],
        ['Немања', 'Немања'],
        ['Сужањ', 'Сужњу'],
        ['Џеј', 'Џеју'],
    ])('should keep Cyrillic digraph letters intact: %s', async (name, expected) => {
        expect(v.call(name)).toEqual(expected);
        expect(await v.make(name)).toEqual(expected);
    });
});