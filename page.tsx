"use client";

import { FormEvent, useEffect, useMemo, useState } from "react";

type Network = {
  id: string;
  name: string;
  area: string;
  subscribers: number;
  status: "نشطة" | "متوقفة";
};

const STORAGE_KEY = "shabakaty-plus-networks-v1";

const initialNetworks: Network[] = [
  { id: "demo-1", name: "شبكة النور", area: "صنعاء", subscribers: 120, status: "نشطة" },
  { id: "demo-2", name: "شبكة الأمل", area: "تعز", subscribers: 85, status: "نشطة" },
];

export default function HomePage() {
  const [networks, setNetworks] = useState<Network[]>(initialNetworks);
  const [ready, setReady] = useState(false);
  const [name, setName] = useState("");
  const [area, setArea] = useState("");
  const [subscribers, setSubscribers] = useState("0");
  const [error, setError] = useState("");

  useEffect(() => {
    try {
      const saved = window.localStorage.getItem(STORAGE_KEY);
      if (saved) {
        const parsed: unknown = JSON.parse(saved);
        if (Array.isArray(parsed)) setNetworks(parsed as Network[]);
      }
    } catch {
      setError("تعذر قراءة البيانات المحفوظة؛ يمكنك متابعة استخدام النسخة التجريبية.");
    } finally {
      setReady(true);
    }
  }, []);

  useEffect(() => {
    if (ready) window.localStorage.setItem(STORAGE_KEY, JSON.stringify(networks));
  }, [networks, ready]);

  const totalSubscribers = useMemo(
    () => networks.reduce((sum, network) => sum + network.subscribers, 0),
    [networks]
  );
  const activeCount = networks.filter((network) => network.status === "نشطة").length;

  function addNetwork(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const cleanName = name.trim();
    const cleanArea = area.trim();
    const count = Number(subscribers);

    if (!cleanName || !cleanArea) {
      setError("يرجى إدخال اسم الشبكة والمنطقة.");
      return;
    }
    if (!Number.isInteger(count) || count < 0) {
      setError("عدد المشتركين يجب أن يكون رقماً صحيحاً غير سالب.");
      return;
    }

    setNetworks((current) => [
      { id: crypto.randomUUID(), name: cleanName, area: cleanArea, subscribers: count, status: "نشطة" },
      ...current,
    ]);
    setName("");
    setArea("");
    setSubscribers("0");
    setError("");
  }

  function deleteNetwork(id: string) {
    setNetworks((current) => current.filter((network) => network.id !== id));
  }

  return (
    <main className="shell">
      <header className="topbar">
        <div className="brand-mark">ش+</div>
        <div>
          <p className="eyebrow">SHABAKATI PLUS</p>
          <h1>شبكتي بلس</h1>
        </div>
        <span className="demo-pill">نسخة تجريبية</span>
      </header>

      <section className="hero">
        <div>
          <p className="eyebrow light">لوحة إدارة الشبكات</p>
          <h2>كل خدمات شبكتك في مكان واحد</h2>
          <p>نموذج أولي لإدارة الشبكات ومتابعة بياناتها محلياً.</p>
        </div>
        <div className="hero-symbol" aria-hidden="true">⌁</div>
      </section>

      <section className="stats" aria-label="الإحصاءات">
        <article className="stat-card"><span>إجمالي الشبكات</span><strong>{networks.length}</strong></article>
        <article className="stat-card"><span>الشبكات النشطة</span><strong>{activeCount}</strong></article>
        <article className="stat-card"><span>إجمالي المشتركين</span><strong>{totalSubscribers.toLocaleString("ar")}</strong></article>
      </section>

      <section className="content-grid">
        <section className="panel">
          <div className="section-heading">
            <div><p className="eyebrow">NETWORKS</p><h2>الشبكات المسجلة</h2></div>
            <span className="count">{networks.length}</span>
          </div>
          {networks.length === 0 ? (
            <div className="empty">لا توجد شبكات حالياً. أضف أول شبكة من النموذج.</div>
          ) : (
            <div className="network-list">
              {networks.map((network) => (
                <article className="network-row" key={network.id}>
                  <div className="network-icon">⌂</div>
                  <div className="network-info">
                    <strong>{network.name}</strong>
                    <span>{network.area} · {network.subscribers.toLocaleString("ar")} مشترك</span>
                  </div>
                  <span className="status">{network.status}</span>
                  <button className="delete-button" onClick={() => deleteNetwork(network.id)} aria-label={`حذف ${network.name}`}>حذف</button>
                </article>
              ))}
            </div>
          )}
        </section>

        <section className="panel form-panel">
          <div className="section-heading"><div><p className="eyebrow">ADD NETWORK</p><h2>إضافة شبكة</h2></div></div>
          <form onSubmit={addNetwork}>
            <label>اسم الشبكة<input value={name} onChange={(e) => setName(e.target.value)} placeholder="مثال: شبكة السلام" maxLength={60} /></label>
            <label>المنطقة<input value={area} onChange={(e) => setArea(e.target.value)} placeholder="مثال: صنعاء" maxLength={60} /></label>
            <label>عدد المشتركين<input type="number" min="0" step="1" value={subscribers} onChange={(e) => setSubscribers(e.target.value)} /></label>
            {error && <p className="error" role="alert">{error}</p>}
            <button className="primary-button" type="submit">+ إضافة الشبكة</button>
          </form>
        </section>
      </section>

      <section className="notice">
        <strong>تنبيه مهم</strong>
        <p>هذه نسخة اختبارية ببيانات محلية فقط. لا تستخدم بيانات أشخاص حقيقية. لا تتضمن حسابات أو دفعاً أو بثاً أو مزامنة بين الأجهزة.</p>
      </section>
      <footer>شبكتي بلس © {new Date().getFullYear()} · إصدار MVP 0.1</footer>
    </main>
  );
}
