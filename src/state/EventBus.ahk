#Requires AutoHotkey v2.0

/**
 * EventBus — Pub/Sub simples para desacoplamento entre motores e UI.
 * Armazena Map de arrays de BoundFunc.
 */
class EventBus {
    static _handlers := Map()

    /**
     * Registra um listener para um evento.
     * @param event  Nome do evento (string)
     * @param fn     BoundFunc ou closure
     */
    static On(event, fn) {
        if !this._handlers.Has(event)
            this._handlers[event] := []
        this._handlers[event].Push(fn)
    }

    /**
     * Remove um listener especifico.
     */
    static Off(event, fn) {
        if !this._handlers.Has(event)
            return
        arr := this._handlers[event]
        idx := 0
        for i, f in arr {
            if f == fn {
                idx := i
                break
            }
        }
        if idx > 0
            arr.RemoveAt(idx)
    }

    /**
     * Dispara todos os listeners de um evento.
     * @param event  Nome do evento
     * @param data   (opcional) Dados passados para os listeners
     */
    static Emit(event, data?) {
        if !this._handlers.Has(event)
            return
        for fn in this._handlers[event]
            IsSet(data) ? fn(data) : fn()
    }

    /**
     * Remove todos os listeners de um evento (ou todos se event omitido).
     */
    static Clear(event?) {
        if IsSet(event)
            this._handlers.Delete(event)
        else
            this._handlers := Map()
    }
}
